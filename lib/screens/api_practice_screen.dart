
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ApiPracticeScreen extends StatefulWidget {
  const ApiPracticeScreen({super.key});

  @override
  State<ApiPracticeScreen> createState() =>
      _ApiPracticeScreenState();
}

class _ApiPracticeScreenState
    extends State<ApiPracticeScreen> {

  bool isLoading = false;
  String result = 'Press a button to test the API.';

  Future<void> testGet() async {
    setState(() {
      isLoading = true;
      result = 'Loading data...';
    });

    try {
      final data = await ApiService.getPost();
      if (!mounted) return;

      setState(() {
        result = 'GET SUCCESS\n\n'
            'Title: ${data['title']}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        result = 'GET ERROR\n\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> testPost() async {
    setState(() {
      isLoading = true;
      result = 'Sending data...';
    });

    try {
      final data = await ApiService.createPost();
      if (!mounted) return;

      setState(() {
        result = 'POST SUCCESS\n\n'
            'Created ID: ${data['id']}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        result = 'POST ERROR\n\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Practice'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: isLoading ? null : testGet,
              child: const Text('Test GET Request'),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: isLoading ? null : testPost,
              child: const Text('Test POST Request'),
            ),

            const SizedBox(height: 25),

            if (isLoading)
              const CircularProgressIndicator(),

            const SizedBox(height: 15),

            Text(
              result,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
