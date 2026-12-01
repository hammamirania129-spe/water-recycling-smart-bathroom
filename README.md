# 💧 Water Recycling in a Smart Bathroom

Mini projet réalisé à l'**ISET Charguia**.
Système intelligent qui **réutilise l'eau du lavabo** pour alimenter la chasse d'eau des toilettes, afin de réduire la consommation d'eau potable.

## 👥 Équipe
- Rania Hammami 
- Douaa Medimagh
- Mohamed Aziz Aloui
- Skander Mhadhbi

## ⚙️ Principe de fonctionnement
1. L'eau du lavabo est collectée dans un **réservoir principal**.
2. Une **mini pompe DC** transfère l'eau vers le **réservoir de la chasse d'eau**.
3. Deux **capteurs ultrasons HC-SR04** mesurent les niveaux d'eau ; l'**Arduino UNO** commande la pompe via un **module relais**.

## ✨ Fonctionnalités
- Mesure des niveaux d'eau (médiane de 5 mesures pour réduire le bruit)
- Pompe automatique : démarre quand le réservoir de chasse est vide et que le réservoir principal contient de l'eau ; s'arrête quand la chasse est pleine ou que le réservoir principal est à sec
- Sécurité : en cas d'erreur de capteur, la pompe est arrêtée
- Application mobile **Flutter** : niveaux d'eau, état de la pompe, alertes, historique, détection de fuite (simulée) avec arrêt de la pompe

## 🧰 Technologies
| Domaine | Outils |
|---|---|
| Électronique | Arduino UNO, 2 × HC-SR04, module relais, mini pompe DC |
| Programmation embarquée | Arduino IDE (C++) |
| Application mobile | Flutter / Dart |
| Simulation | Wokwi |

## 🔌 Branchements (code Arduino)
| Élément | Broche |
|---|---|
| HC-SR04 réservoir principal (TRIG / ECHO) | D2 / D3 |
| HC-SR04 réservoir de chasse (TRIG / ECHO) | D4 / D5 |
| Relais de la pompe | D7 (actif à l'état bas) |

Seuils (distance capteur → surface de l'eau) : réservoir de chasse plein ≤ 5 cm, vide ≥ 15 cm ; réservoir principal sans eau suffisante ≥ 17 cm. À ajuster selon vos récipients.

## 📁 Structure du dépôt
```
arduino/water_recycling/   → code Arduino (.ino)
flutter_app/               → application mobile Flutter
images/                    → photos du prototype et de la simulation
docs/                      → brochure du projet
```

## 🚀 Installation
### Arduino
1. Ouvrir `arduino/water_recycling/water_recycling.ino` dans l'Arduino IDE.
2. Choisir la carte **Arduino UNO** et le bon port.
3. Téléverser le code. Si votre relais est actif à l'état haut, mettre `RELAY_ACTIVE_LOW = false`.

### Application Flutter
```bash
cd flutter_app
flutter pub get
flutter run
```

## 🖥️ Simulation
Circuit Wokwi : [ouvrir la simulation](https://wokwi.com/projects/481156565521888257)

![Simulation Wokwi](images/wokwi-simulation.png)

## 📸 Prototype
![Prototype 1](images/prototype-1.jpg)
![Prototype 2](images/prototype-2.jpg)

## 🎥 Démo
Vidéo de démonstration et présentation du projet sur LinkedIn : [voir le post](https://www.linkedin.com/feed/update/urn:li:activity:7532440084873154560/)

## ⚠️ Limites et perspectives
- L'application Flutter fonctionne actuellement en **mode simulation** (données générées dans l'app, non reliée à l'Arduino).
- L'alimentation de secours par le réseau **SONEDE** (vanne automatique) n'est pas implémentée dans le code Arduino actuel.
- Perspectives : liaison Arduino ↔ application (Bluetooth / Wi-Fi avec ESP32), capteur de fuite réel, électrovanne de secours.
