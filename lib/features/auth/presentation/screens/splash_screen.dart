import 'package:cook_smart/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  
  bool _hasCheckedAuth = false;
  bool _minimumSplashTimeElapsed = false;
  bool _canNavigate = false;

  @override
  void initState() {
    super.initState();

    // Minimum splash screen time (2 seconds)
    Future.delayed(const Duration(seconds: 5), () {
      setState(() {
        _minimumSplashTimeElapsed = true;
        _tryNavigate();
      });
    });

    // Animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
  }

  void _tryNavigate() {
    if (_canNavigate && _minimumSplashTimeElapsed) {
      _navigateBasedOnState();
    }
  }

  void _navigateBasedOnState() {
    final authCubit = context.read<AuthCubit>();
    final state = authCubit.state;
    
    if (state is AuthAuthenticated) {
      Navigator.pushReplacementNamed(
        context,
        '/pantry',
        arguments: state.user,
      );
    } else if (state is AuthUnauthenticated || state is AuthError) {
      Navigator.pushReplacementNamed(context, '/user-form');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // Just update the state, don't navigate immediately
        if (state is AuthLoading) {
          // Still loading
        } else if (state is AuthAuthenticated || 
                   state is AuthUnauthenticated || 
                   state is AuthError) {
          setState(() {
            _canNavigate = true;
          });
          _tryNavigate();
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF8F9FF),
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            // Check auth when widget builds for first time
            if (!_hasCheckedAuth) {
              _hasCheckedAuth = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                context.read<AuthCubit>().checkAuth();
              });
            }
            
            return Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                     Padding(
                      padding: const EdgeInsets.only(left: 40.0),
                      child: Lottie.asset(
                        'lib/assets/animations/Chef.json',
                        width: MediaQuery.of(context).size.width * 0.8,
                      ),
                    ),

                      const SizedBox(height: 10),

                      // 2. Styled Text with Letter Spacing
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color.fromRGBO(21, 16, 65, 1), Color.fromARGB(255, 0, 0, 0)],
                        ).createShader(bounds),
                        child: const Text(
                          'COOKSMART',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 4.0,
                          ),
                        ),
                      ),
                      
                      // const SizedBox(height: 8),
                      // const Text(
                      //   'Smart Cooking Companion',
                      //   style: TextStyle(
                      //     fontSize: 16,
                      //     color: Colors.grey,
                      //   ),
                      // ),
                      // const SizedBox(height: 40),
                      // SizedBox(
                      //   width: 40,
                      //   height: 40,
                      //   child: CircularProgressIndicator(
                      //     strokeWidth: 2,
                      //     valueColor: AlwaysStoppedAnimation<Color>(
                      //       Colors.blueGrey,
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}