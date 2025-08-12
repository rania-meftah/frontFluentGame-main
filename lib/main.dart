import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_flutter_app/blocs/Progress/ProgressBloc.dart';
import 'package:my_flutter_app/blocs/leaderboard/leaderboard_bloc.dart';
import 'package:my_flutter_app/blocs/lesson/lesson_bloc.dart';

import 'package:my_flutter_app/repositories/lesson_repository.dart';

// ✅ Vues
import 'views/AdminWebViewPage.dart';
import 'views/HomeChildPage.dart';
import 'views/salutation_page.dart';
import 'views/parent_profile_page.dart';
import 'views/AddChildPage.dart';
import 'views/ChooseProfilePage.dart';
import 'views/splash_page.dart';
import 'views/login_page.dart';
import 'views/signup_page.dart';
import 'views/forget_password_page.dart';
import 'views/verification_page.dart';
import 'views/NewPasswordPage.dart';
import 'views/select_language_page.dart';
import 'views/edit_parent_page.dart';
import 'views/child_recap_page.dart';
import 'views/leaderboard_page.dart';
import 'views/avatar_selection_page.dart';

import 'blocs/login/auth_bloc.dart';
import 'blocs/signup/signup_bloc.dart';
import 'blocs/forget_password/forget_password_bloc.dart';
import 'blocs/verification/verification_bloc.dart';
import 'blocs/newPassword/new_password_bloc.dart';
import 'blocs/language/language_bloc.dart';
import 'blocs/children/children_bloc.dart';
import 'blocs/parent/parent_bloc.dart';

import 'services/auth_service.dart';
import 'services/language_service.dart';
import 'services/leaderboard_service.dart';

import 'repositories/children_repository.dart';
import 'repositories/parent_repository.dart';

import 'models/user_model.dart';
import 'models/child_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final languageService = LanguageService();

    // 👇 Une seule instance partagée entre les blocs
    final lessonRepo = LessonRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider<ParentBloc>(create: (_) => ParentBloc(ParentRepository())),
        BlocProvider<AuthBloc>(create: (_) => AuthBloc(authService)),
        BlocProvider<SignupBloc>(create: (_) => SignupBloc(authService)),
        BlocProvider<ForgetPasswordBloc>(
          create: (_) => ForgetPasswordBloc(authService),
        ),
        BlocProvider<VerificationBloc>(
          create: (_) => VerificationBloc(authService),
        ),
        BlocProvider<NewPasswordBloc>(
          create: (_) => NewPasswordBloc(authService: authService),
        ),
        BlocProvider<LanguageBloc>(
          create: (_) => LanguageBloc(service: languageService),
        ),
        BlocProvider<ChildrenBloc>(
          create: (_) => ChildrenBloc(ChildrenRepository()),
        ),

        // Leaderboard
        BlocProvider<LeaderboardBloc>(
          create: (_) => LeaderboardBloc(LeaderboardService()),
        ),

        // 👇 ICI la correction : on passe lessonRepo au ProgressBloc
        BlocProvider<ProgressBloc>(create: (_) => ProgressBloc(lessonRepo)),

        // 👇 Et au LessonBloc aussi
        BlocProvider<LessonBloc>(create: (_) => LessonBloc(lessonRepo)),
      ],
      child: MaterialApp(
        title: 'FLUBINGO',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const SplashPage(),
        routes: {
          '/login': (context) => LoginPage(),
          '/signup': (context) => SignupPage(),
          '/admin': (context) => const AdminWebViewPage(),
          '/forget-password': (context) => ForgetPasswordPage(),
          '/verification': (context) => VerificationPage(),
          '/select-language':
              (context) => const SelectLanguagePage(childId: ''),
          '/child-home': (context) => const HomeChildPage(),
          '/choose-profile': (context) => const ChooseProfilePage(),
          '/leaderboard': (context) => LeaderboardPage(initialPeriod: 'today'),
        },
        onGenerateRoute: (settings) {
          final args = settings.arguments as Map<String, dynamic>?;

          switch (settings.name) {
            case '/new_password':
              return MaterialPageRoute(
                builder:
                    (_) => NewPasswordPage(
                      email: args?['email'],
                      code: args?['code'],
                    ),
              );

            case '/add-child':
              return MaterialPageRoute(
                builder:
                    (_) => AddChildPage(
                      parentId: args?['parentId'],
                      token: args?['token'],
                    ),
              );

            case '/user-home':
              return MaterialPageRoute(
                builder:
                    (_) => UserHomePage(
                      childId: args?['childId'],
                      parentId: args?['parentId'],
                      childName: args?['childName'] ?? '',
                      isFirstLogin: args?['isFirstLogin'] ?? false,
                      level: args?['level'],
                    ),
              );

            case '/choose-avatar':
              return MaterialPageRoute(
                builder:
                    (_) => AvatarSelectionPage(
                      childId: args?['childId'],
                      parentId: args?['parentId'],
                    ),
              );

            case '/parent-profile':
              return MaterialPageRoute(
                builder:
                    (_) => ParentProfilePage(
                      parentId: args?['parentId'],
                      token: args?['token'],
                    ),
              );

            case '/edit-parent':
              return MaterialPageRoute(
                builder:
                    (_) => EditParentPage(
                      parentId: args?['parentId'],
                      token: args?['token'],
                      parent: args?['parent'] as ParentModel,
                    ),
              );

            case '/child-recap':
              final args = settings.arguments as Map<String, dynamic>;
              final child = args['child'] as ChildModel;
              return MaterialPageRoute(
                builder: (_) => ChildRecapPage(child: child),
              );

            default:
              return null;
          }
        },
      ),
    );
  }
}
