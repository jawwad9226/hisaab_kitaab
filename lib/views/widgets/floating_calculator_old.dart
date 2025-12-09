import 'package:flutter/material.dart';

class FloatingCalculator extends StatefulWidget {
  final Function(double)? onResultTap;

  const FloatingCalculator({
    Key? key,
    this.onResultTap,
  }) : super(key: key);

  @override
  State<FloatingCalculator> createState() => _FloatingCalculatorState();
}

class _FloatingCalculatorState extends State<FloatingCalculator> {
  String _display = '0';
  String _operation = '';
  double _firstValue = 0;

  void _onNumberPressed(String number) {
    setState(() {
      if (_display == '0') {
        _display = number;
      } else {
        _display += number;
      }
    });
  }

  void _onOperationPressed(String op) {
    setState(() {
      _firstValue = double.parse(_display);
      _operation = op;
      _display = '0';
    });
  }

  void _onEquals() {
    setState(() {
      double secondValue = double.parse(_display);
      double result = 0;
      
      switch (_operation) {
        case '+':
          result = _firstValue + secondValue;
          break;
        case '-':
          result = _firstValue - secondValue;
          break;
        case '×':
          result = _firstValue * secondValue;
          break;
        case '÷':
          result = _firstValue / secondValue;
          break;
        default:
          result = secondValue;
      }
      
      _display = result.toStringAsFixed(2);
      _operation = '';
      _firstValue = 0;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _operation = '';
      _firstValue = 0;
    });
  }

  void _backspace() {
    setState(() {
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => Dialog(
            child: Container(
              width: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Calculator',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white),
                          iconSize: 20,
                        ),
                      ],
                    ),
                  ),

                  // Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Theme.of(context).cardColor,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('7', () => _onNumberPressed('7')),
                            _buildButton('8', () => _onNumberPressed('8')),
                            _buildButton('9', () => _onNumberPressed('9')),
                            _buildButton('÷', () => _onOperationPressed('÷'), Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('4', () => _onNumberPressed('4')),
                            _buildButton('5', () => _onNumberPressed('5')),
                            _buildButton('6', () => _onNumberPressed('6')),
                            _buildButton('×', () => _onOperationPressed('×'), Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('1', () => _onNumberPressed('1')),
                            _buildButton('2', () => _onNumberPressed('2')),
                            _buildButton('3', () => _onNumberPressed('3')),
                            _buildButton('-', () => _onOperationPressed('-'), Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('0', () => _onNumberPressed('0')),
                            _buildButton('.', () => _onNumberPressed('.')),
                            _buildButton('=', _onEquals, Colors.green),
                            _buildButton('+', () => _onOperationPressed('+'), Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('C', _clear, Colors.red),
                            _buildButton('⌫', _backspace, Colors.red),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: const Icon(Icons.calculate),
    );
  }

  Widget _buildButton(String label, VoidCallback onPressed, [Color? color]) {
    return SizedBox(
      width: 60,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.grey[300],
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
