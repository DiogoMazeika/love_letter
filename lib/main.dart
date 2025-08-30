import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'sz sz',
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool _open = false;

  void _openLetter() {
    setState(() {
      _open = !_open;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          return SizedBox(
            width: box.maxWidth,
            height: box.maxHeight,
            child: ColoredBox(
              color: const Color(0XFFF9CDD0),
              child: CartaSuperior(open: _openLetter, isOpen: _open),
            ),
          );
        },
      ),
    );
  }
}

class FlapBorderPainter extends CustomPainter {
  final double tipFactor; // 0.0 = fechado, 1.0 = aberto (pico mais alto)

  FlapBorderPainter({required this.tipFactor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // closed e open positions (ajuste se quiser mover mais/menos)
    final closedTipY = h * 0.5;
    // sube mais quando aberto (faça menor para subir ainda mais)
    final openTipY = h * 0.25;

    // interpola entre fechado e aberto
    final tipY = closedTipY - (closedTipY - openTipY) * tipFactor;
    final tip = Offset(w * 0.5, tipY);

    // afastamento das pontas pra não desenhar exatamente no canto (opcional)
    final margin = 0.0;
    final leftPoint = Offset(margin, 0);
    final rightPoint = Offset(w - margin, 0);

    // controle para a suavidade do "V"
    final controlY = tip.dy - 0;

    final path = Path()
      ..moveTo(leftPoint.dx, leftPoint.dy)
      ..quadraticBezierTo(w * 0.5, controlY, tip.dx, tip.dy)
      ..quadraticBezierTo(w * 0.5, controlY, rightPoint.dx, rightPoint.dy);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.grey.shade800;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FlapBorderPainter oldDelegate) {
    return oldDelegate.tipFactor != tipFactor;
  }
}

class FlapBorderPainter2 extends CustomPainter {
  /// Altura (em pixels) da ponta a partir do topo.
  /// Valores menores deixam a ponta mais próxima do topo (mais pontuda).
  final double tipHeight;

  FlapBorderPainter2({this.tipHeight = 24.0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // pontos na base (embaixo)
    final margin = 0.0;
    final leftPoint = Offset(margin, h);
    final rightPoint = Offset(w - margin, h);

    // ponta central no topo (inversa ao V original)
    final tip = Offset(w * 0.5, tipHeight.clamp(0.0, h));

    // controle para suavizar as curvas — coloque abaixo da ponta
    final controlY = tip.dy + (h - tip.dy) * 0.12;

    final path = Path()
      ..moveTo(leftPoint.dx, leftPoint.dy)
      ..quadraticBezierTo(w * 0.5, controlY, tip.dx, tip.dy)
      ..quadraticBezierTo(w * 0.5, controlY, rightPoint.dx, rightPoint.dy);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.grey.shade800;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FlapBorderPainter2 oldDelegate) {
    return oldDelegate.tipHeight != tipHeight;
  }
}

class CartaSuperior extends StatelessWidget {
  const CartaSuperior({super.key, required this.open, required this.isOpen});

  final Function open;
  final bool isOpen;

  String diferencaEmMesesEDias(DateTime inicio, DateTime fim) {
    if (fim.isBefore(inicio)) {
      DateTime temp = inicio;
      inicio = fim;
      fim = temp;
    }

    int anos = fim.year - inicio.year;
    int meses = fim.month - inicio.month;
    int dias = fim.day - inicio.day;

    if (dias < 0) {
      meses -= 1;
      DateTime mesAnterior = DateTime(fim.year, fim.month, 0);
      dias += mesAnterior.day;
    }

    if (meses < 0) {
      anos -= 1;
      meses += 12;
    }

    String resultado = "";
    if (anos > 0) resultado += "$anos ano${anos > 1 ? 's' : ''}";
    if (anos > 0 && (meses > 0 || dias > 0)) resultado += ", ";
    if (meses > 0) resultado += "$meses m${meses > 1 ? 'eses' : 'ês'}";
    if (meses > 0 && dias > 0) resultado += ", ";
    if (dias > 0) resultado += "$dias dia${dias > 1 ? 's' : ''}";

    return resultado;
  }

  @override
  Widget build(BuildContext context) {
    // TweenAnimationBuilder anima o valor de 0->1 quando isOpen muda.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: isOpen ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      // dentro de CartaSuperior (substitui o builder atual do TweenAnimationBuilder)
      builder: (context, value, child) {
        // value é 0.0 (fechado) .. 1.0 (aberto)
        return CustomPaint(
          painter: FlapBorderPainter(tipFactor: value),
          child: SizedBox.expand(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                final w = constraints.maxWidth;

                // MESMOS VALORES DO PAINTER (mantenha sincronizados)
                final closedTipY = h * 0.55;
                final openTipY = h * 0.10;

                // calcula a posição atual do pico
                final tipY = closedTipY - (closedTipY - openTipY) * value;

                // tamanho do ícone (use a mesma que iconSize no IconButton)
                final iconSize = 66.0;

                final now = DateTime.now();
                final proposal = DateTime.utc(2025, 08, 17);
                final tempo = diferencaEmMesesEDias(proposal, now);

                return Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: (h * 70) / 100,
                      child: Opacity(
                        opacity: value == 0 ? 1 : 0,
                        child: CustomPaint(
                          painter: FlapBorderPainter2(tipHeight: 100),
                          child: Center(
                            child: Text('', style: TextStyle(height: 15)),
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 24,
                      child: Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 16),
                          child: SizedBox(
                            width: w,
                            height: (h * 70) / 100,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0XFFf4f5ef),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(5),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: w,
                                    height: (h * 50) / 100,
                                    child: PageView(
                                      children: List<Widget>.generate(100, (
                                        int index,
                                      ) {
                                        int i = index + 1;
                                        return imgSlider(i);
                                      }),
                                    ),
                                  ),
                                  SizedBox(
                                    width: w,
                                    height: (h * 20) / 100,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: SingleChildScrollView(
                                        child: RichText(
                                          text: TextSpan(
                                            // text: 'Hello \n',
                                            style: DefaultTextStyle.of(
                                              context,
                                            ).style,
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: 'Danieli, \n',
                                                style: TextStyle(
                                                  fontSize: 60,
                                                  fontFamily:
                                                      'PassionsConflict',
                                                  height: 0.8,
                                                ),
                                              ),
                                              TextSpan(
                                                text: '$tempo. ',
                                                style: TextStyle(
                                                  fontSize: 19,
                                                  fontFamily: 'Sofia',
                                                ),
                                              ),
                                              TextSpan(
                                                text: "Placeholder...",
                                                style: TextStyle(
                                                  fontSize: 19,
                                                  fontFamily: 'Sofia',
                                                ),
                                              ),
                                            ],
                                          ),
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
                    ),

                    Positioned(
                      left: 0,
                      right: 0,
                      top: tipY - iconSize / 2,
                      child: Center(
                        child: Column(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.favorite),
                              onPressed: () => open(),
                              iconSize: iconSize,
                              color: const Color.fromARGB(255, 237, 42, 28),
                              tooltip: 'sz sz sz sz',
                            ),
                            value == 0
                                ? Text('Toque para abrir')
                                : value == 1
                                ? Text('Fechar')
                                : Text(''),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget imgSlider(int iTemp) {
    int i = iTemp;
    if (iTemp > 10) {
      i = iTemp % 10;
      if (i == 0) i = 10;
    }
    return LayoutBuilder(
      builder: (context, box) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: (box.maxWidth * 85) / 100,
              height: (box.maxHeight * 85) / 100,
              child: Image(
                fit: BoxFit.contain,
                image: AssetImage('images/img$i.jpeg'),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(10, (int index) {
                int i2 = index + 1;
                return Padding(
                  padding: const EdgeInsets.only(left: 2, right: 2),
                  child: SizedBox(
                    width: 5,
                    height: 5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(100),
                        ),
                        color: i == i2
                            ? const Color(0XFF000040)
                            : Colors.black45,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
