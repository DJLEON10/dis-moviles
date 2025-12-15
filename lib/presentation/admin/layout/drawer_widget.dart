import 'package:cuenta/config/router/router_admin.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DrawerWidget extends StatelessWidget {
  const DrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final drawerRoutes = routerConfigAdmin
        .where((res) => res.inDrawer)
        .toList();
    final currentLocation = GoRouter.of(
      context,
    ).routerDelegate.currentConfiguration.last.matchedLocation;

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(
                        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTKzpdWjpJjV6qNd02sZRNH9MxeUr7Mj87isw&s",
                      ),
                    ),
                    SizedBox(width: 16),
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(
                        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS5TmtqsEZG93_hTGxH7G-XkkH8slcpxy830Q&s",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "192141- Joseph Arevalo",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  "jjarevaloa@ufpso.edu.co",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "192144 - Daniel Leon",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  "djleonm@ufpso.edu.co",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ...drawerRoutes.where((res) => res.inDrawer).map((res) {
            final isSelected = currentLocation == res.patch;

            return ListTile(
              selected: isSelected,
              selectedTileColor: Colors.grey[300],
              title: Text(res.name),
              leading: Icon(res.icon),
              onTap: () {
                Navigator.pop(context);
                if (!isSelected) {
                  context.go(res.patch);
                }
              },
            );
          }),
        ],
      ),
    );
  }
}