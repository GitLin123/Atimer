import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../data/repositories/settings_repository.dart';

/// iOS: Non-Consumable
const proProductId = 'defense_timer_pro';

final proControllerProvider = NotifierProvider<ProController, ProState>(
  ProController.new,
);

class ProState {
  const ProState({
    required this.isPro,
    required this.isLoading,
    required this.storeAvailable,
    required this.product,
    required this.lastError,
  });

  final bool isPro;
  final bool isLoading;
  final bool storeAvailable;
  final ProductDetails? product;
  final String? lastError;

  ProState copyWith({
    bool? isPro,
    bool? isLoading,
    bool? storeAvailable,
    ProductDetails? product,
    String? lastError,
  }) {
    return ProState(
      isPro: isPro ?? this.isPro,
      isLoading: isLoading ?? this.isLoading,
      storeAvailable: storeAvailable ?? this.storeAvailable,
      product: product ?? this.product,
      lastError: lastError,
    );
  }
}

class ProController extends Notifier<ProState> {
  StreamSubscription<List<PurchaseDetails>>? _sub;

  @override
  ProState build() {
    final settings = ref.read(settingsRepositoryProvider);
    final isPro = settings.getBool(SettingsKeys.isPro, defaultValue: false);

    ref.onDispose(() {
      _sub?.cancel();
    });

    return ProState(
      isPro: isPro,
      isLoading: false,
      storeAvailable: true,
      product: null,
      lastError: null,
    );
  }

  SettingsRepository get _settings => ref.read(settingsRepositoryProvider);

  Future<void> init() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, lastError: null);

    try {
      final iap = InAppPurchase.instance;
      final available = await iap.isAvailable();
      if (!available) {
        state = state.copyWith(
          isLoading: false,
          storeAvailable: false,
          product: null,
          lastError: '内购不可用（请检查 App Store / 沙盒账号）',
        );
        return;
      }

      _sub ??= iap.purchaseStream.listen(
        (purchases) {
          // ignore: discarded_futures
          _handlePurchaseUpdates(purchases);
        },
        onError: (Object err, StackTrace st) {
          state = state.copyWith(lastError: '购买流错误：$err');
        },
      );

      final response = await iap.queryProductDetails({proProductId});
      if (response.error != null) {
        state = state.copyWith(
          isLoading: false,
          storeAvailable: true,
          lastError: '拉取商品失败：${response.error}',
        );
        return;
      }

      final product = response.productDetails
          .where((p) => p.id == proProductId)
          .cast<ProductDetails?>()
          .firstWhere((_) => true, orElse: () => null);

      if (product == null) {
        state = state.copyWith(
          isLoading: false,
          storeAvailable: true,
          lastError: '未找到商品（请检查 IAP 配置）',
          product: null,
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        storeAvailable: true,
        product: product,
        lastError: null,
      );
    } catch (e) {
      // Widget tests / simulator without store may throw.
      state = state.copyWith(
        isLoading: false,
        storeAvailable: false,
        lastError: '初始化失败：$e',
      );
    }
  }

  Future<void> buyPro() async {
    state = state.copyWith(lastError: null);

    try {
      await init();
      final product = state.product;
      if (product == null) {
        state = state.copyWith(lastError: '商品未就绪');
        return;
      }

      final purchaseParam = PurchaseParam(productDetails: product);
      final ok = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      if (!ok) {
        state = state.copyWith(lastError: '发起购买失败');
      }
    } catch (e) {
      state = state.copyWith(lastError: '购买失败：$e');
    }
  }

  Future<void> restore() async {
    state = state.copyWith(lastError: null);

    try {
      await init();
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      state = state.copyWith(lastError: '恢复购买失败：$e');
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.pending) {
        continue;
      }

      if (p.status == PurchaseStatus.error) {
        state = state.copyWith(lastError: '购买失败：${p.error}');
      }

      final isTarget = p.productID == proProductId;

      if ((p.status == PurchaseStatus.purchased ||
              p.status == PurchaseStatus.restored) &&
          isTarget) {
        // MVP: do not implement server-side receipt validation.
        await _settings.setBool(SettingsKeys.isPro, true);
        state = state.copyWith(isPro: true);
      }

      if (p.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(p);
        } catch (_) {
          // ignore
        }
      }
    }

    if (kDebugMode) {
      // ignore: avoid_print
      // print('purchase updates handled: ${purchases.length}');
    }
  }
}
