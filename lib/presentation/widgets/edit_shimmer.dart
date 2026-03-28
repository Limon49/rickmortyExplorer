import 'package:flutter/material.dart';

class EditShimmer extends StatelessWidget {
  const EditShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildShimmerField(),
          const SizedBox(height: 16),
          _buildShimmerField(),
          const SizedBox(height: 16),
          _buildShimmerField(),
          const SizedBox(height: 16),
          _buildShimmerField(),
          const SizedBox(height: 16),
          _buildShimmerField(),
          const SizedBox(height: 16),
          _buildShimmerField(),
          const SizedBox(height: 16),
          _buildShimmerField(),
          const Spacer(),
          const SizedBox(height: 16),
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 16,
          width: 80,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
    );
  }
}
