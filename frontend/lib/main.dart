import 'package:flutter/material.dart';
import 'package:grpc/grpc_web.dart';
import 'generated/greet.pbgrpc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter gRPC Web Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter gRPC Web Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _responseMessage = 'No response yet';
  final TextEditingController _controller = TextEditingController();

  // For Web, we must use GrpcWebClientChannel.
  // Note: This requires a gRPC-Web proxy (like Envoy) in front of the gRPC server,
  // OR a server that supports gRPC-Web directly.
  // Standard gRPC server runs on 9090.
  // If using Envoy, it usually maps 8080 -> 9090.
  late GreeterClient _client;

  @override
  void initState() {
    super.initState();
    final channel = GrpcWebClientChannel.xhr(
      Uri.parse('http://localhost:8080'), // Point to your Proxy (Envoy) port
    );
    _client = GreeterClient(channel);
  }

  Future<void> _callGrpc() async {
    final name = _controller.text;
    if (name.isEmpty) return;

    try {
      final response = await _client.sayHello(HelloRequest()..name = name);
      setState(() {
        _responseMessage = response.message;
      });
    } catch (e) {
      setState(() {
        _responseMessage = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Enter your name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _callGrpc,
                child: const Text('Say Hello (gRPC)'),
              ),
              const SizedBox(height: 40),
              Text(
                'Response from Server:',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                _responseMessage,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}