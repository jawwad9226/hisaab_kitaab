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
  bool _shouldResetDisplay = false;

  void _onNumberPressed(String number) {
    setState(() {
      if (_shouldResetDisplay) {
        _display = number;
        _shouldResetDisplay = false;
      } else {
        if (_display == '0' && number != '.') {
          _display = number;
        } else if (number == '.' && _display.contains('.')) {
          return;
        } else {
          _display += number;
        }
      }
    });
  }

  void _onOperationPressed(String op) {
    setState(() {
      _firstValue = double.tryParse(_display) ?? 0;
      _operation = op;
      _shouldResetDisplay = true;
    });
  }

  void _onEquals() {
    setState(() {
      double secondValue = double.tryParse(_display) ?? 0;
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
          result = secondValue != 0 ? _firstValue / secondValue : 0;
          break;
        default:
          result = secondValue;
      }
      
      _display = result.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');
      _operation = '';
      _firstValue = 0;
      _shouldResetDisplay = true;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _operation = '';
      _firstValue = 0;
      _shouldResetDisplay = false;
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              width: 320,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Calculator',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white),
                          iconSize: 24,
                        ),
                      ],
                    ),
                  ),

                  // Display
                  Container(
                    padding: const EdgeInsets.all(20),
                    color: Theme.of(context).cardColor,
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (_operation.isNotEmpty)
                          Text(
                            '$_firstValue $_operation',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          _display,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        // Row 1: 7 8 9 ÷
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('7', () => _onNumberPressed('7'), context),
                            _buildButton('8', () => _onNumberPressed('8'), context),
                            _buildButton('9', () => _onNumberPressed('9'), context),
                            _buildButton('÷', () => _onOperationPressed('÷'), context, Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Row 2: 4 5 6 ×
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('4', () => _onNumberPressed('4'), context),
                            _buildButton('5', () => _onNumberPressed('5'), context),
                            _buildButton('6', () => _onNumberPressed('6'), context),
                            _buildButton('×', () => _onOperationPressed('×'), context, Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Row 3: 1 2 3 -
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildButton('1', () => _onNumberPressed('1'), context),
                            _buildButton('2', () => _onNumberPressed('2'), context),
                            _buildButton('3', () => _onNumberPressed('3'), context),
                            _buildButton('-', () => _onOperationPressed('-'), context, Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Row 4: 0 . = +
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildWideButton('0', () => _onNumberPressed('0'), context),
                            _buildButton('.', () => _onNumberPressed('.'), context),
                            _buildButton('=', _onEquals, context, Colors.green),
                            _buildButton('+', () => _onOperationPressed('+'), context, Colors.orange),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Row 5: C ⌫
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ElevatedButton(
                                  onPressed: _clear,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text('C', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ElevatedButton(
                                  onPressed: _backspace,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Icon(Icons.backspace, size: 20),
                                ),
                              ),
                            ),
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
      elevation: 4,
      backgroundColor: Theme.of(context).primaryColor,
      child: const Icon(Icons.calculate, size: 28),
    );
  }

  Widget _buildButton(String label, VoidCallback onPressed, BuildContext context, [Color? color]) {
    return SizedBox(
      width: 70,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.grey[300],
          foregroundColor: color != null ? Colors.white : Colors.black,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 2,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildWideButton(String label, VoidCallback onPressed, BuildContext context) {
    return SizedBox(
      width: 150,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[300],
          foregroundColor: Colors.black,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 2,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
