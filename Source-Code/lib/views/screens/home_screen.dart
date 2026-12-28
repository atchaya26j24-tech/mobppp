import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/views/widgets/drop_item_card.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final items = viewModel.items;
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppConstants.appName),
          ),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Dropora MVVM architecture ready.\nTap + to add an item.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return DropItemCard(
                          item: item,
                          onToggle: () => viewModel.toggleItem(item.id),
                        );
                      },
                    ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              final nextNumber = items.length + 1;
              viewModel.addItem(
                title: 'Item $nextNumber',
                description: 'Created via HomeViewModel',
              );
            },
            tooltip: 'Add item',
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: viewModel.selectedTabIndex,
            onDestinationSelected: viewModel.selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.layers_outlined),
                selectedIcon: Icon(Icons.layers),
                label: 'Workspace',
              ),
            ],
          ),
        );
      },
    );
  }
}
