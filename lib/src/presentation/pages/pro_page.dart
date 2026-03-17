import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/pro_controller.dart';

class ProPage extends ConsumerStatefulWidget {
  const ProPage({super.key});

  @override
  ConsumerState<ProPage> createState() => _ProPageState();
}

class _ProPageState extends ConsumerState<ProPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(proControllerProvider.notifier).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(proControllerProvider);
    final controller = ref.read(proControllerProvider.notifier);

    final price = state.product?.price;
    final canBuy =
        !state.isPro && !state.isLoading && state.storeAvailable;

    return Scaffold(
      appBar: AppBar(title: const Text('Pro 解锁')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('答辩计时器 Pro', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('一次性买断（Non-Consumable）。'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('解锁内容', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 8),
                  Text('• 无限计划（免费版仅 1 个）'),
                  Text('• 报告高清导出 / 无水印'),
                  Text('• 更多提醒策略与阈值设置（后续逐步开放）'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (state.isPro)
            const Card(
              child: ListTile(
                leading: Icon(Icons.verified),
                title: Text('已解锁 Pro'),
              ),
            )
          else
            FilledButton(
              onPressed: canBuy ? controller.buyPro : null,
              child: Text(price == null ? '立即购买' : '立即购买（$price）'),
            ),

          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: state.isLoading ? null : controller.restore,
            child: const Text('恢复购买（Restore Purchases）'),
          ),

          const SizedBox(height: 8),
          TextButton(
            onPressed: state.isLoading ? null : controller.init,
            child: const Text('刷新商品信息'),
          ),

          if (!state.storeAvailable) ...[
            const SizedBox(height: 12),
            const Text('当前商店不可用，请检查网络或登录状态。'),
          ],

          if (state.lastError != null) ...[
            const SizedBox(height: 12),
            Text(
              state.lastError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
