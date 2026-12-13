import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey.shade50,
      ),
      home: const UtilityBillScreen(),
    );
  }
}

class UtilityBillScreen extends StatefulWidget {
  const UtilityBillScreen({super.key});

  @override
  State<UtilityBillScreen> createState() => _UtilityBillScreenState();
}

class _UtilityBillScreenState extends State<UtilityBillScreen> {
  final TextEditingController _refController = TextEditingController();
  
  // States
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _isError = false;
  String _errorMessage = '';
  
  // Mock Bill Data for Success
  String _billAmount = '';
  String _dueDate = '';

  // Function to simulate Server Response
  Future<void> _checkBill() async {
    final refNumber = _refController.text.trim();

    // Validation: Agar reference number khali hai
    if (refNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a reference number!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _isSuccess = false;
      _isError = false;
    });

    try {
      // Simulating server delay (2 seconds)
      await Future.delayed(const Duration(seconds: 2));

      // 50% chance to simulate success or failure
      bool serverResponse = Random().nextBool();

      if (serverResponse) {
        // Success State
        if (mounted) {
          setState(() {
            _isLoading = false;
            _isSuccess = true;
            _billAmount = 'Rs. ${(Random().nextInt(9000) + 1000)}'; // Random amount between 1000-10000
            _dueDate = '25-Nov-2026';
          });
        }
      } else {
        // Failure State
        throw Exception("Invalid Reference Number or Record Not Found.");
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isError = true;
          _errorMessage = e.toString().replaceAll("Exception: ", "");
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utility Bill Checker', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              
              // Header Icon
              const Icon(Icons.receipt_long, size: 80, color: Colors.teal),
              const SizedBox(height: 15),
              const Text(
                'Check Your Utility Bill',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Enter your 10-digit reference number to check your current bill.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Input Field
              TextField(
                controller: _refController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Reference Number',
                  hintText: 'e.g., 1234567890',
                  prefixIcon: const Icon(Icons.confirmation_number, color: Colors.teal),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.teal, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Check Bill Button
              SizedBox(
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isLoading ? null : _checkBill,
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
                            SizedBox(width: 12),
                            Text('Checking...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        )
                      : const Text('Check Bill', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),

              const SizedBox(height: 30),

              // SUCCESS FEEDBACK (Bill Receipt)
              if (_isSuccess)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.teal.shade200, width: 2),
                    boxShadow: [
                      BoxShadow(color: Colors.teal.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green.shade600, size: 30),
                          const SizedBox(width: 10),
                          const Text('Bill Found!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                      const Divider(height: 30),
                      _buildReceiptRow('Reference No:', _refController.text),
                      _buildReceiptRow('Bill Amount:', _billAmount, isBold: true, color: Colors.red.shade700),
                      _buildReceiptRow('Due Date:', _dueDate),
                      const SizedBox(height: 15),
                      Text('Please pay before the due date to avoid surcharge.', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ],
                  ),
                ),

              // ERROR FEEDBACK
              if (_isError)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for Receipt Rows
  Widget _buildReceiptRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}