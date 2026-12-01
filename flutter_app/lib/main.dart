
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const SmartToiletApp());
}

class SmartToiletApp extends StatelessWidget {
  const SmartToiletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
      ),
      home: const SmartDashboard(),
    );
  }
}

class SmartDashboard extends StatefulWidget {
  const SmartDashboard({super.key});

  @override
  State<SmartDashboard> createState() => _SmartDashboardState();
}

class _SmartDashboardState extends State<SmartDashboard>
    with SingleTickerProviderStateMixin {

  double reservoir = 78;
  double flushTank = 85;

  bool pump = false;
  bool leak = false;
  bool flushing = false;

  int elapsed = 0;

  Timer? simulation;
  late AnimationController pumpAnimation;

  final List<String> alerts = [
    'Système démarré avec succès',
  ];

  @override
  void initState() {
    super.initState();

    pumpAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    simulation = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!mounted) return;

        setState(() {
          updateSimulation();
        });
      },
    );
  }

  @override
  void dispose() {
    simulation?.cancel();
    pumpAnimation.dispose();
    super.dispose();
  }

  // AJOUTER UNE ALERTE AUTOMATIQUE
  void addAlert(String message) {
    final now = DateTime.now();

    String time =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';

    alerts.insert(0, '$time  •  $message');

    if (alerts.length > 6) {
      alerts.removeLast();
    }
  }

  // SIMULATION AUTOMATIQUE
  void updateSimulation() {
    elapsed++;

    int phase = elapsed % 50;

    bool previousLeak = leak;
    bool previousPump = pump;

    // CYCLE DE CHASSE D'EAU
    flushing = phase >= 8 && phase < 12;

    if (phase == 8) {
      flushTank = (flushTank - 35).clamp(0, 100);
      addAlert('Chasse d’eau utilisée');
    }

    // DÉTECTION AUTOMATIQUE DE FUITE
    leak = phase >= 25 && phase < 33;

    if (leak && !previousLeak) {
      addAlert('ALERTE : fuite d’eau détectée !');
      addAlert('Pompe arrêtée par sécurité');
    }

    if (!leak && previousLeak) {
      addAlert('La fuite n’est plus détectée');
      addAlert('Retour au fonctionnement normal');
    }

    // TRANSFERT D'EAU VERS LE RÉSERVOIR DE CHASSE
    if (!leak && flushTank < 95 && reservoir > 10) {
      pump = true;

      flushTank += 2.5;
      reservoir -= 0.7;

      if (flushTank >= 95) {
        flushTank = 95;
        pump = false;
      }
    } else {
      pump = false;
    }

    // FUITE : DIMINUTION DU NIVEAU D'EAU
    if (leak) {
      reservoir -= 1.5;
      flushTank -= 0.3;

      if (reservoir < 0) reservoir = 0;
      if (flushTank < 0) flushTank = 0;

      pump = false;
    }

    // APPROVISIONNEMENT NORMAL DU RÉSERVOIR PRINCIPAL
    if (!leak && reservoir < 78) {
      reservoir += 0.3;
      if (reservoir > 78) reservoir = 78;
    }

    // ALERTES DE NIVEAU FAIBLE
    if (reservoir <= 20 && reservoir > 18) {
      addAlert('Attention : niveau du réservoir principal faible');
    }

    if (flushTank <= 20 && flushTank > 18) {
      addAlert('Attention : niveau du réservoir de chasse faible');
    }

    // ANIMATION DE LA POMPE
    if (pump) {
      if (!pumpAnimation.isAnimating) {
        pumpAnimation.repeat();
      }
    } else {
      pumpAnimation.stop();
      pumpAnimation.reset();
    }

    if (pump != previousPump) {
      if (pump) {
        addAlert('Pompe mise en marche');
      } else if (!leak) {
        addAlert('Pompe arrêtée');
      }
    }
  }

  // ÉTAT DU RÉSERVOIR PRINCIPAL
  String get reservoirStatus {
    if (reservoir <= 0) return 'VIDE';
    if (reservoir <= 20) return 'CRITIQUE';
    if (reservoir <= 35) return 'FAIBLE';
    if (reservoir >= 95) return 'PLEIN';
    return 'NORMAL';
  }

  // ÉTAT DU RÉSERVOIR DE CHASSE
  String get flushStatus {
    if (flushTank <= 0) return 'VIDE';
    if (flushTank <= 20) return 'CRITIQUE';
    if (flushTank <= 35) return 'FAIBLE';
    if (flushTank >= 95) return 'PLEIN';
    return 'NORMAL';
  }

  String get generalStatus {
    if (leak || reservoir <= 20 || flushTank <= 10) {
      return 'CRITIQUE';
    }

    if (reservoir <= 35 || flushTank <= 35) {
      return 'ATTENTION';
    }

    return 'NORMAL';
  }

  Color get generalColor {
    if (generalStatus == 'CRITIQUE') {
      return const Color(0xFFEF4444);
    }

    if (generalStatus == 'ATTENTION') {
      return const Color(0xFFF59E0B);
    }

    return const Color(0xFF34D399);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111C2E),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SMART TOILET',
              style: TextStyle(
                color: Color(0xFF38BDF8),
                fontSize: 19,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              'TABLEAU DE SURVEILLANCE',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  color: Color(0xFF34D399),
                  size: 9,
                ),
                SizedBox(width: 6),
                Text(
                  'EN DIRECT',
                  style: TextStyle(
                    color: Color(0xFF34D399),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Vue d’ensemble',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Surveillance intelligente du système d’eau',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 22),

            // ÉTAT GÉNÉRAL
            etatGeneral(),

            const SizedBox(height: 25),

            const Text(
              'NIVEAUX D’EAU',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 13),

            // DEUX JAUGES
            Row(
              children: [
                Expanded(
                  child: jaugeEau(
                    titre: 'RÉSERVOIR',
                    valeur: reservoir,
                    statut: reservoirStatus,
                    couleur: const Color(0xFF38BDF8),
                    icone: Icons.water_drop,
                    unite: 'L / 100 L',
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: jaugeEau(
                    titre: 'CHASSE D’EAU',
                    valeur: flushTank,
                    statut: flushStatus,
                    couleur: const Color(0xFFA78BFA),
                    icone: Icons.waves,
                    unite: 'L / 100 L',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'SURVEILLANCE DE LA POMPE',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 13),

            pompeCard(),

            const SizedBox(height: 16),

            // FUITE
            fuiteCard(),

            const SizedBox(height: 25),

            // ALERTES
            Row(
              children: [
                const Icon(
                  Icons.notifications_active,
                  color: Color(0xFF38BDF8),
                ),
                const SizedBox(width: 9),
                const Text(
                  'HISTORIQUE DES ALERTES',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${alerts.length} événements',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            alertesCard(),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'SMART TOILET • OPTIMISATION DE L’EAU',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  // CARTE ÉTAT GÉNÉRAL
  Widget etatGeneral() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: generalColor.withOpacity(0.10),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: generalColor.withOpacity(0.65),
        ),
      ),
      child: Row(
        children: [
          Icon(
            leak ? Icons.warning_amber_rounded : Icons.shield,
            color: generalColor,
            size: 34,
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ÉTAT DU SYSTÈME',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  generalStatus,
                  style: TextStyle(
                    color: generalColor,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.circle,
            color: generalColor,
            size: 11,
          ),
        ],
      ),
    );
  }

  // JAUGE CIRCULAIRE ANIMÉE
  Widget jaugeEau({
    required String titre,
    required double valeur,
    required String statut,
    required Color couleur,
    required IconData icone,
    required String unite,
  }) {
    Color etatCouleur = valeur <= 20
        ? const Color(0xFFEF4444)
        : valeur <= 35
            ? const Color(0xFFF59E0B)
            : const Color(0xFF34D399);

    return Container(
      height: 255,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF172438),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: couleur.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: couleur.withOpacity(0.06),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            titre,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),

          const Spacer(),

          SizedBox(
            width: 125,
            height: 125,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: valeur / 100,
                  ),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeInOut,
                  builder: (context, progress, child) {
                    return SizedBox(
                      width: 125,
                      height: 125,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 11,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white10,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(couleur),
                      ),
                    );
                  },
                ),

                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icone,
                      color: couleur,
                      size: 21,
                    ),

                    const SizedBox(height: 3),

                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: valeur,
                      ),
                      duration: const Duration(milliseconds: 900),
                      builder: (context, value, child) {
                        return Text(
                          '${value.toInt()}%',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Spacer(),

          Text(
            '${valeur.toStringAsFixed(1)} $unite',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 7),

          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: etatCouleur.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statut,
              style: TextStyle(
                color: etatCouleur,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SURVEILLANCE DE LA POMPE
  Widget pompeCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF172438),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: pump
              ? const Color(0xFF34D399).withOpacity(0.5)
              : Colors.white10,
        ),
      ),
      child: Row(
        children: [
          RotationTransition(
            turns: pumpAnimation,
            child: Icon(
              Icons.settings,
              color: pump
                  ? const Color(0xFF34D399)
                  : Colors.white38,
              size: 52,
            ),
          ),

          const SizedBox(width: 17),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'POMPE À EAU',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  pump
                      ? 'Transfert d’eau en cours'
                      : leak
                          ? 'Arrêt de sécurité'
                          : 'En attente',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: pump
                  ? const Color(0xFF34D399).withOpacity(0.12)
                  : Colors.white10,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              pump ? 'MARCHE' : 'ARRÊT',
              style: TextStyle(
                color: pump
                    ? const Color(0xFF34D399)
                    : Colors.white54,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DÉTECTION DE FUITE
  Widget fuiteCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: leak
            ? const Color(0xFF451E2A)
            : const Color(0xFF172438),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: leak
              ? const Color(0xFFEF4444)
              : Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Icon(
            leak
                ? Icons.warning_amber_rounded
                : Icons.verified_user,
            color: leak
                ? const Color(0xFFFB7185)
                : const Color(0xFF34D399),
            size: 32,
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DÉTECTION DE FUITE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  leak
                      ? 'Fuite d’eau détectée !'
                      : 'Aucune fuite détectée',
                  style: TextStyle(
                    color: leak
                        ? const Color(0xFFFB7185)
                        : const Color(0xFF34D399),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            leak ? Icons.error : Icons.check_circle,
            color: leak
                ? const Color(0xFFEF4444)
                : const Color(0xFF34D399),
            size: 25,
          ),
        ],
      ),
    );
  }

  // HISTORIQUE DES ALERTES
  Widget alertesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF172438),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: alerts.map((alert) {
          bool isLeak =
              alert.toLowerCase().contains('fuite');

          return ListTile(
            dense: true,
            leading: Icon(
              isLeak
                  ? Icons.warning_amber_rounded
                  : Icons.notifications_active,
              color: isLeak
                  ? const Color(0xFFFB7185)
                  : const Color(0xFF38BDF8),
              size: 21,
            ),
            title: Text(
              alert,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}



