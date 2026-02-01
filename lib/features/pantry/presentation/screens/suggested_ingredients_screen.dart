// presentation/screens/suggested_ingredients_screen.dart
import 'package:cook_smart/features/pantry/presentation/bloc/recipe/recipe_bloc.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/recipe/recipe_bloc_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SuggestedIngredientsScreen extends StatelessWidget {
  final int userId;

  const SuggestedIngredientsScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredient Suggestions'),
      ),
      body: BlocConsumer<RecipeBloc, RecipeState>(
        listener: (context, state) {
          if (state is RecipeError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is RecipeLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is SuggestedIngredientsLoaded) {
            return _buildSuggestionsList(state.suggestedIngredients);
          }
          
          if (state is RecipeError) {
            return Center(child: Text(state.message));
          }
          
          return Center(
            child: ElevatedButton(
              onPressed: () {
                context.read<RecipeBloc>().add(
                  LoadSuggestedIngredients(userId, limit: 10),
                );
              },
              child: const Text('Load Suggestions'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSuggestionsList(List<String> suggestions) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.deepOrange[100],
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              suggestion,
              style: const TextStyle(fontSize: 16),
            ),
            subtitle: Text(
              'Add this to unlock more recipes',
              style: TextStyle(color: Colors.grey[600]),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.add_shopping_cart, color: Colors.deepOrange),
              onPressed: () {
                // TODO: Implement adding to shopping list
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added "$suggestion" to shopping list')),
                );
              },
            ),
          ),
        );
      },
    );
  }
}