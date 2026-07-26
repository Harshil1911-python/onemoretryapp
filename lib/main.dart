import 'package:flutter/material.dart';

void main() {
  runApp(const SereniaCalculatorApp());
}

class SereniaCalculatorApp extends StatelessWidget {
  const SereniaCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SereniaCalculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: const Color(0xFF6C63FF),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';

  double? _firstOperand;
  String? _pendingOperator;
  bool _shouldResetDisplay = false;

  void _onDigitPressed(String digit) {
    setState(() {
      if (_display == '0' || _shouldResetDisplay) {
        _display = digit;
        _shouldResetDisplay = false;
      } else {
        _display += digit;
      }
    });
  }

  void _onDecimalPressed() {
    setState(() {
      if (_shouldResetDisplay) {
        _display = '0.';
        _shouldResetDisplay = false;
        return;
      }
      if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _onClearPressed() {
    setState(() {
      _display = '0';
      _expression = '';
      _firstOperand = null;
      _pendingOperator = null;
      _shouldResetDisplay = false;
    });
  }

  void _onOperatorPressed(String operator) {
    setState(() {
      final currentValue = double.tryParse(_display) ?? 0;

      if (_pendingOperator != null && !_shouldResetDisplay) {
        _firstOperand = _calculate(_firstOperand ?? 0, currentValue, _pendingOperator!);
        _display = _formatNumber(_firstOperand!);
      } else {
        _firstOperand = currentValue;
      }

      _expression = '${_formatNumber(_firstOperand!)} $operator';
      _pendingOperator = operator;
      _shouldResetDisplay = true;
    });
  }

  void _onEqualsPressed() {
    setState(() {
      if (_pendingOperator == null || _firstOperand == null) return;
      final currentValue = double.tryParse(_display) ?? 0;
      final result = _calculate(_firstOperand!, currentValue, _pendingOperator!);
      _expression = '${_formatNumber(_firstOperand!)} $_pendingOperator ${_formatNumber(currentValue)} =';
      _display = _formatNumber(result);
      _firstOperand = null;
      _pendingOperator = null;
      _shouldResetDisplay = true;
    });
  }

  void _onBackspacePressed() {
    setState(() {
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
    });
  }

  void _onPlusMinusPressed() {
    setState(() {
      final currentValue = double.tryParse(_display) ?? 0;
      _display = _formatNumber(currentValue * -1);
    });
  }

  double _calculate(double a, double b, String operator) {
    switch (operator) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? double.nan : a / b;
      default:
        return b;
    }
  }

  String _formatNumber(double value) {
    if (value.isNaN) return 'Error';
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    String result = value.toString();
    if (result.length > 12) {
      result = value.toStringAsPrecision(10);
    }
    return result;
  }

  Widget _buildButton(
    String label, {
    Color? backgroundColor,
    Color? textColor,
    VoidCallback? onPressed,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: AspectRatio(
          aspectRatio: flex == 2 ? 2.2 : 1,
          child: Material(
            color: backgroundColor ?? const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(100),
            child: InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: onPressed ?? () => _onDigitPressed(label),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: textColor ?? Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF6C63FF);
    const operatorBg = Color(0xFF3A3550);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SereniaCalculator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: const TextStyle(fontSize: 20, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildButton('C',
                            backgroundColor: const Color(0xFF444444),
                            onPressed: _onClearPressed),
                        _buildButton('⌫',
                            backgroundColor: const Color(0xFF444444),
                            onPressed: _onBackspacePressed),
                        _buildButton('±',
                            backgroundColor: const Color(0xFF444444),
                            onPressed: _onPlusMinusPressed),
                        _buildButton('÷',
                            backgroundColor: operatorBg,
                            textColor: accent,
                            onPressed: () => _onOperatorPressed('÷')),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('7'),
                        _buildButton('8'),
                        _buildButton('9'),
                        _buildButton('×',
                            backgroundColor: operatorBg,
                            textColor: accent,
                            onPressed: () => _onOperatorPressed('×')),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('4'),
                        _buildButton('5'),
                        _buildButton('6'),
                        _buildButton('-',
                            backgroundColor: operatorBg,
                            textColor: accent,
                            onPressed: () => _onOperatorPressed('-')),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('1'),
                        _buildButton('2'),
                        _buildButton('3'),
                        _buildButton('+',
                            backgroundColor: operatorBg,
                            textColor: accent,
                            onPressed: () => _onOperatorPressed('+')),
                      ],
                    ),
                    Row(
                      children: [
                        _buildButton('0', flex: 2),
                        _buildButton('.', onPressed: _onDecimalPressed),
                        _buildButton('=',
                            backgroundColor: accent,
                            onPressed: _onEqualsPressed),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
