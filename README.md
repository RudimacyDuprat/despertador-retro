# Despertador Retrô 8-bit

App de despertador para Android e iPhone (Flutter), no visual de jogos antigos,
que toca as suas músicas de jogos.

## O que o app faz

- **Início**: mostra o relógio, o próximo alarme e seus alarmes. Use ON/OFF para ligar ou desligar cada um.
- **+ NOVO**: escolha a hora (setas ▲▼, ou toque no número para digitar), os dias da semana e a música.
  Se não marcar nenhum dia, o alarme toca uma vez só.
- **♪ MÚSICAS (Sound Test)**: use **+ ADICIONAR MÚSICA** para colocar MP3, WAV ou OGG do celular.
  Toque numa música para ouvir. Segure para remover.
- **Quando toca**: a tela "WAKE UP!" aparece. Aperte **A** 5 vezes para desligar, ou **B** para soneca de 5 minutos.
- Já vem com um bipe 8-bit original como som padrão.

## 📲 Baixar no celular (Android)

Abra este link no navegador do celular:
**https://github.com/RudimacyDuprat/despertador-retro/releases/latest/download/despertador-retro.apk**

Depois de baixar, toque no arquivo e permita "instalar apps desta fonte". Esse link sempre traz a versão mais nova.

## Como o APK é gerado

1. Crie uma conta em github.com (se ainda não tiver) e crie um repositório novo, por exemplo `despertador-retro`.
2. Envie todos os arquivos desta pasta para o repositório, **incluindo a pasta `.github`**.
3. No repositório, abra a aba **Actions**. O build "Gerar APK" começa sozinho e leva uns 5–8 minutos.
4. Quando ficar verde ✅, clique nele. Em **Artifacts**, baixe o arquivo **despertador-retro-apk**.
5. Passe o `app-release.apk` para o celular e abra o arquivo. O Android vai pedir para
   "permitir instalar apps desta fonte": aceite.
6. Na primeira vez que abrir o app, **permita as notificações e os alarmes exatos**. Sem isso, o despertador pode não tocar.

Cada vez que você mudar o código e enviar de novo, um APK novo é gerado.

## Rodando no seu computador (opcional)

Precisa do [Flutter](https://docs.flutter.dev/get-started/install) instalado.

```bash
flutter create . --platforms=android,ios --org com.retro --project-name despertador_retro
flutter pub get
flutter run
```

O `flutter create .` só cria as pastas que faltam (android/ios) e não apaga o código do app.
Se o build reclamar de `minSdk`, abra `android/app/build.gradle.kts` e troque
`minSdk = flutter.minSdkVersion` por `minSdk = 24`.

## iPhone (precisa de um Mac com Xcode)

Depois do `flutter create`, faça estes ajustes, pedidos pelo pacote de alarme:

1. Em `ios/Runner/Info.plist`, adicione:
   ```xml
   <key>UIBackgroundModes</key>
   <array>
     <string>fetch</string>
     <string>audio</string>
   </array>
   <key>BGTaskSchedulerPermittedIdentifiers</key>
   <array>
     <string>com.gdelataillade.fetch</string>
   </array>
   ```
2. Em `ios/Runner/AppDelegate.swift`, adicione `import UserNotifications` e `import alarm` no topo, e
   dentro de `application(_:didFinishLaunchingWithOptions:)`:
   ```swift
   UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
   SwiftAlarmPlugin.registerBackgroundTasks()
   ```
3. No `ios/Podfile`, use `platform :ios, '13.0'`.

No iPhone, o alarme só toca se o app **não** for fechado à força (deslizando para cima). Isso é uma limitação do iOS.

## Onde está cada coisa

| Arquivo | O que é |
|---|---|
| `lib/main.dart` | Inicia o app e abre a tela "WAKE UP!" quando o alarme toca |
| `lib/store.dart` | Salva alarmes e músicas, e agenda os alarmes no sistema |
| `lib/models.dart` | Alarme, música e cálculo do próximo horário |
| `lib/theme.dart` | Cores, fontes e botões pixelados |
| `lib/screens/` | As 4 telas: início, músicas, editar alarme e tocando |
| `lib/widgets/pixel_art.dart` | Sol e sininho em pixel art |
| `assets/` | Fontes Press Start 2P e VT323 (licença OFL) e o bipe 8-bit |

## Sobre as músicas

Coloque só músicas que você tem no seu celular, para uso pessoal. Se um dia for publicar o app
na loja, não inclua trilhas de jogos no app, porque elas têm direitos autorais.
