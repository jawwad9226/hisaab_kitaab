import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  String _currentExpression = '';
  String _operation = '';
  double _firstValue = 0;
  bool _shouldResetDisplay = false;
  List<String> _calculationHistory = [];
  bool _hasError = false;
  String _errorMessage = '';

  // For keyboard input
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _keyboardController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _keyboardController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    // Load calculation history from shared preferences if needed
    // For now, we'll keep it in memory
  }

  Future<void> _saveHistory() async {
    // Save calculation history to shared preferences if needed
  }

  void _onNumberPressed(String number, StateSetter setState) {
    setState(() {
      if (_hasError) {
        _clear(setState);
        return;
      }


      if (_shouldResetDisplay) {
        _display = number;
        _currentExpression = number;
        _shouldResetDisplay = false;
      } else {
        if (_display == '0' && number != '.') {
          _display = number;
          _currentExpression = number;
        } else if (number == '.' && _display.contains('.')) {
          return; // Prevent multiple decimal points
        } else {
          _display += number;
          _currentExpression += number;
        }
      }
    });
  }

  void _onOperationPressed(String op, StateSetter setState) {
    setState(() {
      if (_hasError) {
        _clear(setState);
        return;
      }


      double currentValue = double.tryParse(_display) ?? 0;

      // If there's a pending operation, calculate it first
      if (_operation.isNotEmpty) {
        double result = _calculate(_firstValue, currentValue, _operation);
        if (result.isInfinite || result.isNaN) {
          _showError('Invalid operation', setState);
          return;
        }
        _display = _formatResult(result);
        _firstValue = result;
      } else {
        _firstValue = currentValue;
      }

      _operation = op;
      _currentExpression = '${_formatResult(_firstValue)} $op ';
      _shouldResetDisplay = true;
    });
  }

  void _onEquals(StateSetter setState) {
    setState(() {
      if (_hasError) {
        _clear(setState);
        return;
      }


      double currentValue = double.tryParse(_display) ?? 0;
      double result = _calculate(_firstValue, currentValue, _operation);

      if (result.isInfinite) {
        _showError('Cannot divide by zero', setState);
        return;
      }

      if (result.isNaN) {
        _showError('Invalid calculation', setState);
        return;
      }

      String formattedResult = _formatResult(result);
      String calculation = '${_currentExpression}$currentValue = $formattedResult';

      // Add to history
      _calculationHistory.insert(0, calculation);
      if (_calculationHistory.length > 20) {
        _calculationHistory = _calculationHistory.sublist(0, 20);
      }
      _saveHistory();

      _display = formattedResult;
      _currentExpression = calculation;
      _firstValue = result;
      _operation = '';
      _shouldResetDisplay = true;
    });
  }

  double _calculate(double first, double second, String operation) {
    switch (operation) {
      case '+':
        return first + second;
      case '-':
        return first - second;
      case '×':
        return first * second;
      case '÷':
        if (second == 0) return double.infinity;
        return first / second;
      default:
        return second;
    }
  }

  String _formatResult(double value) {
    if (value.isInfinite) return 'Error';
    if (value.isNaN) return 'Error';

    // Handle very large numbers
    if (value.abs() >= 1e12) {
      return value.toStringAsExponential(6);
    }

    // Handle very small numbers
    if (value.abs() > 0 && value.abs() < 1e-6) {
      return value.toStringAsExponential(6);
    }

    // Format decimal numbers, remove trailing zeros
    String result = value.toStringAsFixed(10).replaceAll(RegExp(r'0+$'), '');
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }

    return result;
  }

  void _showError(String message, StateSetter setState) {
    setState(() {
      _hasError = true;
      _errorMessage = message;
      _display = message;
      _currentExpression = '';
      _operation = '';
      _firstValue = 0;
      _shouldResetDisplay = false;
    });
  }

  void _clear(StateSetter setState) {
    setState(() {
      _display = '0';
      _currentExpression = '';
      _operation = '';
      _firstValue = 0;
      _shouldResetDisplay = false;
      _hasError = false;
      _errorMessage = '';
    });
  }

  void _clearEntry(StateSetter setState) {
    setState(() {
      _display = '0';
      if (_currentExpression.isNotEmpty) {
        // Keep the expression but reset display
        _shouldResetDisplay = true;
      }
    });
  }

  void _backspace(StateSetter setState) {
    setState(() {
      if (_hasError) {
        _clear(setState);
        return;
      }


      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
        _currentExpression = _currentExpression.substring(0, _currentExpression.length - 1);
      } else {
        _display = '0';
        _currentExpression = '';
      }
    });
  }

  void _copyResult(StateSetter setState) {
    if (!_hasError && _display != '0') {
      Clipboard.setData(ClipboardData(text: _display));
      // Could show a brief snackbar here
    }
  }

  void _pasteValue(StateSetter setState) async {
    ClipboardData? data = await Clipboard.getData('text/plain');
    if (data?.text != null) {
      String pastedText = data!.text!.trim();
      double? value = double.tryParse(pastedText);
      if (value != null) {
        setState(() {
          _display = _formatResult(value);
          _currentExpression = _display;
          _shouldResetDisplay = true;
        });
      }
    }
  }

  void _handleKeyPress(LogicalKeyboardKey key, StateSetter setState) {
    if (key == LogicalKeyboardKey.digit0 || key == LogicalKeyboardKey.numpad0) {
      _onNumberPressed('0', setState);
    } else if (key == LogicalKeyboardKey.digit1 || key == LogicalKeyboardKey.numpad1) {
      _onNumberPressed('1', setState);
    } else if (key == LogicalKeyboardKey.digit2 || key == LogicalKeyboardKey.numpad2) {
      _onNumberPressed('2', setState);
    } else if (key == LogicalKeyboardKey.digit3 || key == LogicalKeyboardKey.numpad3) {
      _onNumberPressed('3', setState);
    } else if (key == LogicalKeyboardKey.digit4 || key == LogicalKeyboardKey.numpad4) {
      _onNumberPressed('4', setState);
    } else if (key == LogicalKeyboardKey.digit5 || key == LogicalKeyboardKey.numpad5) {
      _onNumberPressed('5', setState);
    } else if (key == LogicalKeyboardKey.digit6 || key == LogicalKeyboardKey.numpad6) {
      _onNumberPressed('6', setState);
    } else if (key == LogicalKeyboardKey.digit7 || key == LogicalKeyboardKey.numpad7) {
      _onNumberPressed('7', setState);
    } else if (key == LogicalKeyboardKey.digit8 || key == LogicalKeyboardKey.numpad8) {
      _onNumberPressed('8', setState);
    } else if (key == LogicalKeyboardKey.digit9 || key == LogicalKeyboardKey.numpad9) {
      _onNumberPressed('9', setState);
    } else if (key == LogicalKeyboardKey.period || key == LogicalKeyboardKey.numpadDecimal) {
      _onNumberPressed('.', setState);
    } else if (key == LogicalKeyboardKey.add || key == LogicalKeyboardKey.numpadAdd) {
      _onOperationPressed('+', setState);
    } else if (key == LogicalKeyboardKey.minus || key == LogicalKeyboardKey.numpadSubtract) {
      _onOperationPressed('-', setState);
    } else if (key == LogicalKeyboardKey.asterisk || key == LogicalKeyboardKey.numpadMultiply) {
      _onOperationPressed('×', setState);
    } else if (key == LogicalKeyboardKey.slash || key == LogicalKeyboardKey.numpadDivide) {
      _onOperationPressed('÷', setState);
    } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter || key == LogicalKeyboardKey.equal) {
      _onEquals(setState);
    } else if (key == LogicalKeyboardKey.backspace) {
      _backspace(setState);
    } else if (key == LogicalKeyboardKey.escape) {
      _clear(setState);
    } else if (key == LogicalKeyboardKey.keyC && HardwareKeyboard.instance.isControlPressed) {
      _copyResult(setState);
    } else if (key == LogicalKeyboardKey.keyV && HardwareKeyboard.instance.isControlPressed) {
      _pasteValue(setState);
    }
  }

  void _showHistory(StateSetter setState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calculation History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: _calculationHistory.isEmpty
              ? const Center(child: Text('No calculations yet'))
              : ListView.builder(
                  itemCount: _calculationHistory.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text(
                      _calculationHistory[index],
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    onTap: () {
                      // Could implement reusing calculation
                      Navigator.pop(context);
                    },
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _calculationHistory.clear();
                _saveHistory();
              });
              Navigator.pop(context);
            },
            child: const Text('Clear History', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setState) => RawKeyboardListener(
              focusNode: _focusNode,
              onKey: (RawKeyEvent event) {
                if (event is RawKeyDownEvent) {
                  _handleKeyPress(event.logicalKey, setState);
                }
              },
              child: AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                contentPadding: EdgeInsets.zero,
                content: Container(
                  width: 340,
                  constraints: const BoxConstraints(maxHeight: 600, minHeight: 550),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with History button
                      Container(
                        padding: const EdgeInsets.all(14),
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
                                fontSize: 16,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => _showHistory(setState),
                                  icon: const Icon(Icons.history, color: Colors.white),
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  tooltip: 'History',
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.close, color: Colors.white),
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Display - Enhanced with copy functionality
                      GestureDetector(
                        onLongPress: () => _copyResult(setState),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Upper line - Equation/Input (medium text)
                              SizedBox(
                                height: 28,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  reverse: true,
                                  child: Text(
                                    _currentExpression.isNotEmpty ? _currentExpression : ' ',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: _currentExpression.isNotEmpty ? Colors.grey[700] : Colors.transparent,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: 'monospace',
                                      height: 1.2,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Lower line - Result (large text)
                              SizedBox(
                                height: 40,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  reverse: true,
                                  child: Text(
                                    _display,
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                      height: 1.1,
                                      color: _hasError ? Colors.red : null,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ),
                              if (_hasError) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Long press to copy result',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Long press to copy • Tap buttons or use keyboard',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      // Buttons
                      Flexible(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                // Row 1: 7 8 9 ÷
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildNumberButton('7', () => _onNumberPressed('7', setState)),
                                    _buildNumberButton('8', () => _onNumberPressed('8', setState)),
                                    _buildNumberButton('9', () => _onNumberPressed('9', setState)),
                                    _buildOperationButton('÷', () => _onOperationPressed('÷', setState)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Row 2: 4 5 6 ×
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildNumberButton('4', () => _onNumberPressed('4', setState)),
                                    _buildNumberButton('5', () => _onNumberPressed('5', setState)),
                                    _buildNumberButton('6', () => _onNumberPressed('6', setState)),
                                    _buildOperationButton('×', () => _onOperationPressed('×', setState)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Row 3: 1 2 3 -
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildNumberButton('1', () => _onNumberPressed('1', setState)),
                                    _buildNumberButton('2', () => _onNumberPressed('2', setState)),
                                    _buildNumberButton('3', () => _onNumberPressed('3', setState)),
                                    _buildOperationButton('-', () => _onOperationPressed('-', setState)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Row 4: CE C 0 . ⌫
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildControlButton('CE', () => _clearEntry(setState), Colors.orange.shade600),
                                    _buildControlButton('C', () => _clear(setState), Colors.red.shade400),
                                    _buildNumberButton('0', () => _onNumberPressed('0', setState)),
                                    _buildNumberButton('.', () => _onNumberPressed('.', setState)),
                                    _buildControlButton('⌫', () => _backspace(setState), Colors.grey.shade600),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                // Row 5: Paste = +
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildControlButton('📋', () => _pasteValue(setState), Colors.blue.shade600),
                                    const SizedBox(width: 16),
                                    _buildEqualsButton('=', () => _onEquals(setState)),
                                    const SizedBox(width: 16),
                                    _buildOperationButton('+', () => _onOperationPressed('+', setState)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      elevation: 4,
      backgroundColor: Theme.of(context).primaryColor,
      child: const Icon(Icons.calculate, size: 24),
    );
  }

  Widget _buildNumberButton(String label, VoidCallback onPressed) {
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.all(2),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[100],
          foregroundColor: Colors.black87,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildOperationButton(String label, VoidCallback onPressed) {
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.all(2),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.9),
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton(String label, VoidCallback onPressed, Color color) {
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.all(2),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: color.withOpacity(0.3), width: 1),
          ),
          padding: EdgeInsets.zero,
        ),
        child: label == '⌫'
            ? Icon(Icons.backspace, size: 20, color: color)
            : Text(
                label,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
      ),
    );
  }

  Widget _buildEqualsButton(String label, VoidCallback onPressed) {
    return Container(
      width: 120,
      height: 60,
      margin: const EdgeInsets.all(2),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade500,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
