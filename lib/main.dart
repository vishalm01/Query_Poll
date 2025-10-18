import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Screens
import 'login_screen.dart';
import 'signup.dart';
import 'student/student_dashboard.dart';
import 'faculty/faculty_dashboard.dart';
import 'student/student_poll_screen.dart';
import 'faculty/faculty_poll_screen.dart';
import 'student/join_class_screen.dart';
import 'faculty/post_query_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const QueryPollApp());
}

class QueryPollApp extends StatelessWidget {
  const QueryPollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Query Poll',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Arial',
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/joinClass': (context) => const JoinClassScreen(),
      },
      onGenerateRoute: (settings) {
        final name = settings.name;
        final args = settings.arguments as Map<String, dynamic>? ?? {};

        switch (name) {
          case '/studentDashboard':
            final studentUid = args['studentUid'] as String?;
            if (studentUid == null) {
              return _errorRoute("Missing studentUid for Student Dashboard");
            }
            return MaterialPageRoute(
              builder: (_) => StudentDashboard(studentUid: studentUid),
            );

          case '/facultyDashboard':
            final facultyUid = args['facultyUid'] as String?;
            if (facultyUid == null) {
              return _errorRoute("Missing facultyUid for Faculty Dashboard");
            }
            return MaterialPageRoute(
              builder: (_) => FacultyDashboard(facultyUid: facultyUid),
            );

          case '/studentPoll':
            final map = args as Map<String, dynamic>?;
            final courseId = map != null ? map['courseId'] as String? : null;
            final studentUid = map != null ? map['studentUid'] as String? : null;
            if (courseId == null || studentUid == null) {
              return _errorRoute("Missing courseId or studentUid for /studentPoll");
            }
            return MaterialPageRoute(
              builder: (_) => StudentPollScreen(
                courseId: courseId,
                studentUid: studentUid,
              ),
              settings: settings,
            );

          case '/facultyPoll':
            final courseCode = args['courseCode'] as String?;
            final courseTitle = args['courseTitle'] as String?;
            if (courseCode == null || courseTitle == null) {
              return _errorRoute("Missing courseCode or courseTitle for Faculty Poll");
            }
            return MaterialPageRoute(
              builder: (_) => FacultyPollScreen(
                courseCode: courseCode,
                courseTitle: courseTitle,
              ),
            );

          case '/postQuery':
            final courseCode = args['courseCode'] as String?;
            if (courseCode == null) {
              return _errorRoute("Missing courseCode for Post Query");
            }
            return MaterialPageRoute(
              builder: (_) => PostQueryScreen(courseCode: courseCode),
            );

          default:
            return _errorRoute("Page not found: $name");
        }
      },
    );
  }

  MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text("Routing Error")),
        body: Center(
          child: Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.redAccent),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
