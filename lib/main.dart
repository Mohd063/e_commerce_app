import 'package:e_commerce_app/core/api/api_client.dart';
import 'package:e_commerce_app/core/theme/app_theme.dart';
import 'package:e_commerce_app/features/auth/bloc/auth_bloc.dart';
import 'package:e_commerce_app/features/auth/screens/login_screen.dart';
import 'package:e_commerce_app/features/cart/bloc/cart_bloc.dart';
import 'package:e_commerce_app/features/cart/bloc/cart_event.dart';
import 'package:e_commerce_app/features/products/bloc/product_bloc.dart';
import 'package:e_commerce_app/features/products/screens/product_list_screen.dart';
import 'package:e_commerce_app/features/wishlist/bloc/wishlist_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:e_commerce_app/features/cart/model/cart_model.dart';
import 'package:e_commerce_app/features/products/models/product_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive initialization
  await Hive.initFlutter();
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(CartItemAdapter());

  // Open boxes
  final cartBox = await Hive.openBox<CartItem>('cartBox');
  final wishlistBox = await Hive.openBox<Product>('wishlistBox');
  await Hive.openBox('authBox');

  runApp(MyApp(cartBox: cartBox, wishlistBox: wishlistBox));
}

class MyApp extends StatefulWidget {
  final Box<CartItem> cartBox;
  final Box<Product> wishlistBox;

  const MyApp({super.key, required this.cartBox, required this.wishlistBox});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light; // default light

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthBloc(apiClient: apiClient)..add(CheckAuthStatusEvent()),
        ),
        BlocProvider(
          create: (_) =>
              ProductBloc(apiClient: apiClient)..add(FetchProducts()),
        ),
        BlocProvider(
            create: (_) => CartBloc(cartBox: widget.cartBox)..add(LoadCart())),
        BlocProvider(create: (_) => WishlistBloc()..add(LoadWishlist())),
      ],
      child: MaterialApp(
        title: 'E-Commerce Mini App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        debugShowCheckedModeBanner: false,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            } else if (state is AuthAuthenticated) {
              return ProductListScreen(
                onToggleTheme: _toggleTheme, // pass callback here
              );
            } else {
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}
