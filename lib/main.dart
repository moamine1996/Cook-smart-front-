import 'package:cook_smart/features/pantry/data/repositories/recipe_repository_impl.dart';
import 'package:cook_smart/features/pantry/domain/repositories/RecipeRepository.dart';
import 'package:cook_smart/features/pantry/services/pantry_service.dart';
import 'package:cook_smart/features/pantry/services/recipe_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// AUTH
import 'package:cook_smart/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:cook_smart/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cook_smart/features/auth/data/services/user_api_service.dart';
import 'package:cook_smart/features/auth/domain/entities/user.dart';
import 'package:cook_smart/features/auth/domain/repositories/user_repository.dart';
import 'package:cook_smart/features/auth/domain/usecases/get_saved_user.dart';
import 'package:cook_smart/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cook_smart/features/auth/presentation/screens/splash_screen.dart';

// PANTRY
import 'package:cook_smart/features/pantry/data/datasources/pantry_remote_datasource.dart';
import 'package:cook_smart/features/pantry/data/repositories/pantry_repository_impl.dart';
import 'package:cook_smart/features/pantry/domain/usecases/get_user_ingredients.dart';
import 'package:cook_smart/features/pantry/domain/usecases/add_ingredient.dart';
import 'package:cook_smart/features/pantry/domain/usecases/update_ingredient.dart';
import 'package:cook_smart/features/pantry/domain/usecases/delete_ingredient.dart';
import 'package:cook_smart/features/pantry/domain/usecases/scan_barcode.dart';
import 'package:cook_smart/features/pantry/domain/usecases/scan_image.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/pantry_bloc.dart';
import 'package:cook_smart/features/pantry/presentation/bloc/pantry_event.dart';
import 'package:cook_smart/features/pantry/presentation/screens/pantry_screen.dart';
import 'package:cook_smart/features/pantry/presentation/screens/user_form_screen.dart';
import 'package:provider/provider.dart';

void main() {
  /// ---------- AUTH DEPENDENCIES ----------
  final authRepository = AuthRepositoryImpl(
    AuthLocalDatasource(),
  );

  final userRepository = UserRepository(
    UserApiService(),
  );

  /// ---------- PANTRY DEPENDENCIES ----------
  // First, create an instance of PantryService
  final pantryService = PantryService(); 


   /// ---------- RECIPE DEPENDENCIES ----------
  final recipeService = RecipeService();

  // Then use it in your data source
  final pantryRemoteDataSource = PantryRemoteDataSourceImpl(pantryService: pantryService);
  final pantryRepository = PantryRepositoryImpl(remoteDataSource: pantryRemoteDataSource);

  // Initialize all use cases
  final getUserIngredients = GetUserIngredients(pantryRepository);
  final addIngredient = AddIngredient(pantryRepository);
  final updateIngredient = UpdateIngredient(pantryRepository);
  final deleteIngredient = DeleteIngredient(pantryRepository);
  final scanBarcode = ScanBarcode(pantryRepository);
  final scanImage = ScanImage(pantryRepository);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(
            getSavedUser: GetSavedUser(authRepository),
            repository: userRepository,
            authRepository: authRepository,
          ),
        ),
      ],
      child: MyApp(
        getUserIngredients: getUserIngredients,
        addIngredient: addIngredient,
        updateIngredient: updateIngredient,
        deleteIngredient: deleteIngredient,
        scanBarcode: scanBarcode,
        scanImage: scanImage,
        recipeRepository: RecipeRepositoryImpl(recipeService: recipeService),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final GetUserIngredients getUserIngredients;
  final AddIngredient addIngredient;
  final UpdateIngredient updateIngredient;
  final DeleteIngredient deleteIngredient;
  final ScanBarcode scanBarcode;
  final ScanImage scanImage;
  final RecipeRepository recipeRepository; // Add this


  const MyApp({
    super.key,
    required this.getUserIngredients,
    required this.addIngredient,
    required this.updateIngredient,
    required this.deleteIngredient,
    required this.scanBarcode,
    required this.scanImage,
    required this.recipeRepository, // Add this
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CookSmart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          primary: Color.fromRGBO(21, 16, 65, 1),
          seedColor: Color.fromRGBO(21, 16, 65, 1),
          brightness: Brightness.light,
          contrastLevel: 0.8,
        ),
        
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/user-form': (_) => const UserFormScreen(),
      },

      /// Pantry needs a User + PantryBloc with all use cases
     onGenerateRoute: (settings) {
        if (settings.name == '/pantry') {
          final user = settings.arguments as User;

          return MaterialPageRoute(
            builder: (_) => MultiProvider(
              providers: [
                BlocProvider(
                  create: (_) => PantryBloc(
                    getUserIngredients: getUserIngredients,
                    addIngredient: addIngredient,
                    updateIngredient: updateIngredient,
                    deleteIngredient: deleteIngredient,
                    scanBarcode: scanBarcode,
                    scanImage: scanImage,
                  )..add(LoadIngredientsEvent(user.id!)),
                ),
                Provider<RecipeRepository>.value(
                  value: recipeRepository,
                ),
              ],
              child: PantryScreen(user: user),
            ),
            fullscreenDialog: true,
          );
        }
        return null;
      },
    );
  }
}