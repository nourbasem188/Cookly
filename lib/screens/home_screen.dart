import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _service = MealService();
  final _quickSearches = ['Chicken', 'Beef', 'Fish', 'Cake', 'Pasta'];

  late Future<List<Meal>> _future;
  String _selected = 'Chicken';

  @override
  void initState() {
    super.initState();
    _future = _service.searchMeals(_selected);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load(String query) {
    setState(() {
      _selected = query;
      _future = _service.searchMeals(query);
    });
  }

  void _submitSearch() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      _load(_searchController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search form with validation
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Form(
            key: _formKey,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (_) => _submitSearch(),
                    decoration: const InputDecoration(
                      hintText: 'Search for a meal...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Type something to search';
                      }
                      if (value.trim().length < 2) {
                        return 'At least 2 characters';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submitSearch,
                  child: const Text('Search'),
                ),
              ],
            ),
          ),
        ),

        // Quick search chips (AnimatedContainer = implicit animation)
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: _quickSearches.length,
            itemBuilder: (context, i) {
              final label = _quickSearches[i];
              final isSelected = label == _selected;
              return GestureDetector(
                onTap: () => _load(label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(6),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.deepOrange : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Results
        Expanded(
          child: FutureBuilder<List<Meal>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return ErrorView(
                  message: 'Could not load recipes.\nCheck your internet connection.',
                  onRetry: () => _load(_selected),
                );
              }
              final meals = snapshot.data ?? [];
              if (meals.isEmpty) {
                return const Center(child: Text('No recipes found'));
              }
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: meals.length,
                itemBuilder: (context, i) => MealCard(meal: meals[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}
