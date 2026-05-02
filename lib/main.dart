import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const PasswordCheckerApp());
}

class PasswordCheckerApp extends StatelessWidget {
  const PasswordCheckerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Password Checker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PasswordCheckerPage(),
    );
  }
}

class PasswordCheckerPage extends StatefulWidget {
  const PasswordCheckerPage({super.key});

  @override
  State<PasswordCheckerPage> createState() => _PasswordCheckerPageState();
}

class _PasswordCheckerPageState extends State<PasswordCheckerPage> {
  final TextEditingController passwordController = TextEditingController();

  bool showPassword = false;
  String strength = 'Enter a password';
  int score = 0;
  List<String> feedback = [];

  final List<String> commonPasswords = [
    '123456',
    'password',
    '123456789',
    'qwerty',
    'admin',
    'letmein',
    'welcome',
    'abc123'
  ];

  void checkPassword(String password) {
    int newScore = 0;
    List<String> newFeedback = [];

    if (password.isEmpty) {
      setState(() {
        strength = 'Enter a password';
        score = 0;
        feedback = [];
      });
      return;
    }

    if (password.length >= 8) {
      newScore++;
    } else {
      newFeedback.add('Use at least 8 characters.');
    }

    if (RegExp(r'[A-Z]').hasMatch(password)) {
      newScore++;
    } else {
      newFeedback.add('Add uppercase letters.');
    }

    if (RegExp(r'[a-z]').hasMatch(password)) {
      newScore++;
    } else {
      newFeedback.add('Add lowercase letters.');
    }

    if (RegExp(r'[0-9]').hasMatch(password)) {
      newScore++;
    } else {
      newFeedback.add('Add numbers.');
    }

    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      newScore++;
    } else {
      newFeedback.add('Add symbols like @, #, \$, %.');
    }

    if (commonPasswords.contains(password.toLowerCase())) {
      newScore = 0;
      newFeedback.add('This password is too common.');
    }

    String newStrength;

    if (newScore <= 2) {
      newStrength = 'Weak';
    } else if (newScore <= 4) {
      newStrength = 'Medium';
    } else {
      newStrength = 'Strong';
    }

    setState(() {
      strength = newStrength;
      score = newScore;
      feedback = newFeedback;
    });
  }

  void generatePassword() {
    const upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const lower = 'abcdefghijklmnopqrstuvwxyz';
    const numbers = '0123456789';
    const symbols = '@#\$%&*!?';
    const allChars = upper + lower + numbers + symbols;

    final random = Random.secure();

    String password = '';
    password += upper[random.nextInt(upper.length)];
    password += lower[random.nextInt(lower.length)];
    password += numbers[random.nextInt(numbers.length)];
    password += symbols[random.nextInt(symbols.length)];

    for (int i = 0; i < 8; i++) {
      password += allChars[random.nextInt(allChars.length)];
    }

    final shuffled = password.split('')..shuffle(random);
    final finalPassword = shuffled.join();

    passwordController.text = finalPassword;
    checkPassword(finalPassword);
  }

  void copyPassword() {
    Clipboard.setData(
      ClipboardData(text: passwordController.text),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Strong password copied successfully.'),
      ),
    );
  }

  Color getStrengthColor() {
    if (strength == 'Strong') return Colors.green;
    if (strength == 'Medium') return Colors.orange;
    if (strength == 'Weak') return Colors.red;
    return Colors.grey;
  }

  String estimateCrackTime() {
    if (score <= 2) return 'Very fast to crack';
    if (score <= 4) return 'Could take longer, but still risky';
    return 'Much harder to crack';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 115, 24, 16),
      body: Center(
        child: Container(
          width: 430,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 253, 210, 82),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 25,
                offset: const Offset(0, 12),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.security, size: 58, color: Colors.indigo),
              const SizedBox(height: 12),
              const Text(
                'Password Strength Checker',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Check, generate, and copy a strong password.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 25),

              TextField(
                controller: passwordController,
                obscureText: !showPassword,
                onChanged: checkPassword,
                decoration: InputDecoration(
                  labelText: 'Enter password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: generatePassword,
                  icon: const Icon(Icons.auto_fix_high),
                  label: const Text('Generate Strong Password'),
                ),
              ),

              const SizedBox(height: 22),

              LinearProgressIndicator(
                value: score / 5,
                minHeight: 10,
                color: getStrengthColor(),
                backgroundColor: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),

              const SizedBox(height: 18),

              Text(
                strength,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: getStrengthColor(),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                estimateCrackTime(),
                style: const TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 18),

              if (strength == 'Strong')
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: copyPassword,
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy Password'),
                  ),
                ),

              const SizedBox(height: 20),

              if (feedback.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: feedback
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber,
                                size: 18,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item)),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}