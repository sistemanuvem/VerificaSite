# VerificaSite

Aplicativo multiplataforma (Windows e Android) para monitorar a disponibilidade e o tempo de resposta de links/sites, com notificações automáticas quando algo sai do ar ou fica lento.

## Funcionalidades

- Cadastro de múltiplos links, cada um com nome e URL próprios.
- Por link, é possível configurar:
  - **Timeout** (em milissegundos): tempo máximo aceitável de resposta.
  - **Intervalo** (em segundos): de quanto em quanto tempo o link é reverificado.
- Verificação HTTP real, medindo o tempo de resposta e o status:
  - 🟢 **Online** — respondeu dentro do timeout com status 2xx/3xx.
  - 🟠 **Lento** — não respondeu dentro do timeout configurado.
  - 🔴 **Offline** — erro de conexão ou status HTTP de erro (4xx/5xx).
- Notificação do sistema quando um link fica offline, fica lento, ou volta a ficar online.
- Monitoramento contínuo em segundo plano:
  - **Windows**: ao fechar a janela, o app minimiza para a bandeja do sistema em vez de encerrar, mantendo o monitoramento ativo. Clique no ícone da bandeja reabre a janela.
  - **Android**: roda como um *foreground service* (com notificação persistente, exigida pelo próprio Android) para continuar verificando os links mesmo com o app fechado.
- Interface para adicionar, editar, ativar/desativar e remover links, com indicador colorido de status, tempo de resposta e horário da última checagem.

## Tecnologia

Construído em [Flutter](https://flutter.dev) (Dart) — um único código-fonte gera os apps nativos para Windows e Android.

Principais pacotes utilizados:

| Pacote | Uso |
|---|---|
| `http` | Requisições HTTP para verificar cada link |
| `shared_preferences` | Persistência local da lista de links (compatível com acesso a partir de isolates diferentes) |
| `flutter_local_notifications` | Notificações no Android |
| `local_notifier` | Notificações no Windows (o `flutter_local_notifications` não suporta Windows) |
| `flutter_foreground_task` | Serviço em primeiro plano no Android, para monitorar com o app fechado |
| `window_manager` / `tray_manager` | Minimizar para a bandeja do sistema no Windows |
| `permission_handler` | Solicitar permissão de notificações no Android 13+ |

## Estrutura do projeto

```
lib/
  models/monitored_link.dart       # Modelo de dados de um link monitorado
  services/
    link_repository.dart           # Persistência (SharedPreferences)
    link_checker.dart              # Lógica da checagem HTTP (online/lento/offline)
    notification_service.dart      # Notificações (Android + Windows)
    monitor_scheduler.dart         # Verifica links "devidos" e dispara notificações em transições de status
    monitor_controller.dart        # Inicia/para o monitoramento (foreground service no Android, Timer no Windows)
    foreground_task_handler.dart   # Handler do foreground service Android
  screens/
    home_screen.dart               # Lista de links monitorados
    link_form_screen.dart          # Formulário de adicionar/editar link
  widgets/link_tile.dart           # Item da lista com status colorido
  main.dart                        # Inicialização (notificações, tray/window no Windows, rotas)
```

## Como rodar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e configurado (`flutter doctor` sem erros), incluindo toolchain do Windows (Visual Studio com carga de trabalho "Desktop development with C++") e do Android (Android SDK + um dispositivo/emulador).

```bash
flutter pub get

# Windows
flutter run -d windows

# Android (com um dispositivo/emulador conectado)
flutter run -d <id-do-dispositivo>
```

### Gerando builds

```bash
# Windows (gera o .exe em build/windows/x64/runner/Release)
flutter build windows

# Android (gera o .apk em build/app/outputs/flutter-apk)
flutter build apk --debug   # para testes
flutter build apk --release # para distribuição (requer configurar assinatura própria)
```

## Permissões no Android

Na primeira execução, o app solicita permissão de notificações (obrigatória a partir do Android 13). Como o monitoramento em segundo plano usa um *foreground service*, uma notificação persistente e discreta ("Monitorando seus links em segundo plano") fica visível enquanto o monitoramento estiver ativo — esse é um requisito do próprio Android para manter o serviço rodando de forma confiável.
