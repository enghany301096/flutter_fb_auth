import 'package:flutter/material.dart';
import 'package:flutter_fb_auth/flutter_fb_auth.dart';

void main() => runApp(const MaterialApp(home: LoginPage()));

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  Map<String, dynamic>? _user;
  String _status = 'Logged out';

  Future<void> _login() async {
    final result = await FacebookAuth.instance.login(
      permissions: const ['public_profile', 'email'],
    );
    if (result.status == LoginStatus.success) {
      final user = await FacebookAuth.instance.getUserData();
      setState(() {
        _user = user;
        _status = 'Logged in';
      });
    } else {
      setState(() => _status = '${result.status}: ${result.message}');
    }
  }

  Future<void> _logout() async {
    await FacebookAuth.instance.logOut();
    setState(() {
      _user = null;
      _status = 'Logged out';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('flutter_fb_auth')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_status),
            if (_user != null) Text(_user!['name']?.toString() ?? ''),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _user == null ? _login : _logout,
              child: Text(_user == null ? 'Log in with Facebook' : 'Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
