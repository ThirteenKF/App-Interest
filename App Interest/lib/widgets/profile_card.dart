import 'package:flutter/material.dart';

import '../models/user_profile.dart';

class ProfileCard extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onVisibilityToggled;

  const ProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onVisibilityToggled,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Avatar(photoUrl: profile.photoUrl, isVerified: profile.isVerified),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profile.name,
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _Rating(rating: profile.rating),
                      ],
                    ),
                    if (profile.profession != null && profile.profession!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          profile.profession!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    const SizedBox(height: 8),
                    _ChipsWrap(values: profile.interests, icon: Icons.favorite_outline, color: Colors.pinkAccent),
                    const SizedBox(height: 4),
                    _ChipsWrap(values: profile.skills, icon: Icons.handyman_outlined, color: Colors.blueAccent),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(profile.isVisible ? Icons.visibility : Icons.visibility_off, size: 18),
                        const SizedBox(width: 6),
                        Text(profile.isVisible ? 'Visible' : 'Hidden', style: Theme.of(context).textTheme.bodySmall),
                        const Spacer(),
                        if (onVisibilityToggled != null)
                          Switch(
                            value: profile.isVisible,
                            onChanged: onVisibilityToggled,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? photoUrl;
  final bool isVerified;
  const _Avatar({required this.photoUrl, required this.isVerified});

  @override
  Widget build(BuildContext context) {
    final image = photoUrl == null || photoUrl!.isEmpty
        ? const CircleAvatar(radius: 28, child: Icon(Icons.person))
        : CircleAvatar(radius: 28, backgroundImage: NetworkImage(photoUrl!));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        image,
        if (isVerified)
          const Positioned(
            right: -2,
            bottom: -2,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Colors.white,
              child: Icon(Icons.verified, size: 16, color: Colors.lightBlue),
            ),
          ),
      ],
    );
  }
}

class _Rating extends StatelessWidget {
  final double rating;
  const _Rating({required this.rating});

  @override
  Widget build(BuildContext context) {
    final value = rating.clamp(0.0, 5.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 18),
        const SizedBox(width: 4),
        Text(value.toStringAsFixed(1), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ChipsWrap extends StatelessWidget {
  final List<String> values;
  final IconData icon;
  final Color color;
  const _ChipsWrap({required this.values, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: -8,
      children: values.take(6).map((v) {
        return Chip(
          label: Text(v),
          avatar: Icon(icon, size: 16, color: color),
          visualDensity: VisualDensity.compact,
          side: BorderSide.none,
        );
      }).toList(),
    );
  }
}


