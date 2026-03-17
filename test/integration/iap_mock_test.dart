import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:defense_timer/src/presentation/controllers/pro_controller.dart';
import 'package:defense_timer/src/presentation/pages/pro_page.dart';

void main() {
  testWidgets('IAP mock integration', (tester) async {
    await tester.pump();

    // 模拟 IAP 不可用（例如：模拟器）
    final controller = _FakeProController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          proControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(
          home: ProPage(),
        ),
      ),
    );

    // 等待自动初始化
    await tester.pump();

    // 验证初始化状态
    final state = controller.state;
    expect(state.isPro, false);
    expect(state.isLoading, false);
    expect(state.product, isNotNull);
    expect(state.lastError, null);

    // 手动刷新（幂等）
    await controller.init();
    await tester.pump();
    expect(controller.state.isLoading, false);
    expect(controller.state.product, isNotNull);
    expect(controller.state.lastError, null);

    // 模拟购买成功
    await controller.buyPro();
    await tester.pump();
    expect(controller.state.isPro, true);
    expect(controller.state.lastError, null);

    // 模拟恢复购买
    await controller.restore();
    await tester.pump();
    expect(controller.state.isPro, true);
    expect(controller.state.lastError, null);
  });
}

class _FakeProController extends ProController {
  _FakeProController() : super();

  @override
  ProState build() {
    return const ProState(
      isPro: false,
      isLoading: false,
      storeAvailable: true,
      product: null,
      lastError: null,
    );
  }

  @override
  Future<void> init() async {
    state = state.copyWith(isLoading: true, lastError: null);
    // 模拟商品查询成功
    state = state.copyWith(
      isLoading: false,
      product: _mockProductDetails(),
    );
  }

  @override
  Future<void> buyPro() async {
    state = state.copyWith(lastError: null);
    // 模拟购买成功
    state = state.copyWith(isPro: true);
  }

  @override
  Future<void> restore() async {
    state = state.copyWith(lastError: null);
    // 模拟恢复成功
    state = state.copyWith(isPro: true);
  }
}

class _ProductDetailsMock extends ProductDetails {
  _ProductDetailsMock()
      : super(
          id: proProductId,
          title: '答辩计时器 Pro',
          description: '一次性买断（Non-Consumable）',
          price: '¥18.00',
          rawPrice: 18.0,
          currencyCode: 'CNY',
          currencySymbol: '¥',
        );
}

ProductDetails _mockProductDetails() => _ProductDetailsMock();
