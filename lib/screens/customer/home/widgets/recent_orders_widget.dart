import 'package:flutter/material.dart';

class RecentOrdersWidget extends StatelessWidget {
  final String customerId;

  const RecentOrdersWidget({
    super.key,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Center(
        child: Text(
          'لا توجد طلبات سابقة',
          style: TextStyle(
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
