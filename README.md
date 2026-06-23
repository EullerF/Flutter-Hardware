# flutter_sensores_demo

Aplicação Flutter didática desenvolvida para o **Exame Didático** do Concurso Público para Professor de Ensino Superior — Disciplina **Programação para Dispositivos Móveis II**.

**Tema:** Desenvolvimento de Aplicações Móveis em Flutter: Acesso à Câmera, GPS e Sensores.

---

##  Objetivo

Demonstrar visualmente o fluxo de solicitação de permissões e o funcionamento dos plugins `camera`, `geolocator` e `sensors_plus`, ilustrando os conceitos de:

- **Plugin** vs **Package** (com e sem código nativo)
- **Platform Channel** (ponte Dart ↔ nativo)
- **MethodChannel** → `Future` (resposta única)
- **EventChannel** → `Stream` (fluxo contínuo)
- Gestão do ciclo de vida (`dispose()`)

---

##  Telas da Aplicação

| Tela | Plugin | Tipo | Conceito |
|------|--------|------|---------|
| **Home** | — | — | Visão geral arquitetural |
| **Câmera** | `camera` | MethodChannel → Future | Permissão + inicialização + dispose |
| **GPS** | `geolocator` | MethodChannel + EventChannel | Future vs Stream |
| **Sensores** | `sensors_plus` | EventChannel → Stream | Alta frequência, sem permissão |

---

##  Pré-requisitos

- Flutter SDK 3.x (estável)
- Android SDK (API 21+)
- JDK 17
- Dispositivo físico Android ou emulador com APIs de câmera/GPS habilitadas

---

##  Instalação do Flutter (Windows)

### Opção 1: Instalação manual (recomendada)

```powershell
# 1. Baixar o SDK do Flutter
# Acesse: https://docs.flutter.dev/get-started/install/windows
# Baixe o arquivo .zip e extraia em C:\flutter

# 2. Adicionar ao PATH (PowerShell — sessão atual)
$env:PATH += ";C:\flutter\bin"

# 3. Verificar instalação
flutter doctor

# 4. Aceitar licenças Android
flutter doctor --android-licenses
```

### Opção 2: Via Chocolatey

```powershell
choco install flutter
```

---

## Como Rodar o Projeto

```powershell
# 1. Clone ou navegue até a pasta do projeto
cd "C:\Users\SUPORTE\Desktop\Dev\14 - Antigravity\Flutter"

# 2. Instalar dependências
flutter pub get

# 3. Verificar dispositivos disponíveis
flutter devices

# 4. Rodar no dispositivo/emulador
flutter run

# 5. Para rodar em modo release (mais rápido)
flutter run --release
```

---

##  Dependências Principais

```yaml
camera: ^0.11.0+2          # Plugin oficial de câmera (CameraX)
geolocator: ^13.0.2        # GPS e localização multiplataforma
sensors_plus: ^6.1.1       # Acelerômetro, giroscópio, barômetro
permission_handler: ^11.3.1 # Gerenciamento de permissões
```

---

##  Estrutura do Projeto

```
lib/
├── main.dart                    # Ponto de entrada
├── screens/
│   ├── home_screen.dart         # Tela inicial com cards
│   ├── camera_screen.dart       # Demonstração de câmera
│   ├── gps_screen.dart          # Demonstração de GPS
│   └── sensors_screen.dart      # Demonstração de sensores
└── widgets/
    ├── concept_card.dart        # Card de conceito didático
    ├── permission_status_badge.dart  # Status de permissão
    └── code_snippet.dart        # Exibição de código

android/
└── app/src/main/
    └── AndroidManifest.xml      # Declarações de permissão
```

---

##  Permissões Android (AndroidManifest.xml)

```xml
<!-- Câmera -->
<uses-permission android:name="android.permission.CAMERA" />

<!-- GPS foreground -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

<!-- Sensores: NÃO precisam de permissão -->
```

---

##  Referências Bibliográficas

- **ZAMMETTI, F.** *Flutter na prática: Melhore seu Desenvolvimento Mobile com o SDK Open Source Mais Recente do Google.* São Paulo: Novatec, 2020.
- **MARINHO, L. H.** *Iniciando com Flutter Framework: Desenvolva aplicações móveis no Dart Side!* São Paulo: Casa do Código, 2020.

---
