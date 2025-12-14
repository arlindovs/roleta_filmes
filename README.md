# 🎰 Roleta Filmes

App híbrido Flutter para ajudar usuários a escolher um filme ou série através de uma roleta interativa, conectado à API TMDB.

## ✨ Features

- 🎡 **Roleta Interativa** - Animação suave de roleta para sortear filmes/séries
- 🎬 **Filtros Avançados** - Gênero, ano, nota, atores
- 🌐 **Multi-idioma** - PT-BR, EN-US, ES-ES
- 💾 **Offline** - Cache local com Hive
- ❤️ **Favoritos** - Salve seus resultados favoritos
- 📱 **Cross-platform** - Android e iOS

## 🛠️ Tech Stack

| Tecnologia | Uso |
|------------|-----|
| Flutter 3.x | Framework mobile |
| Hive | Banco de dados local |
| Dio | Cliente HTTP |
| Provider | State management |
| TMDB API | Dados de filmes/séries |
| flutter_fortune_wheel | Animação da roleta |
| easy_localization | Internacionalização |

## 📁 Estrutura

```
lib/
├── main.dart                    # Entry point
├── core/
│   ├── constants/               # API constants
│   └── theme/                   # App theme
├── data/
│   ├── models/                  # Data models
│   └── services/                # TMDB & Hive services
└── presentation/
    ├── providers/               # State management
    ├── screens/                 # UI screens
    └── widgets/                 # Reusable widgets
```

## 🚀 Getting Started

### Pré-requisitos

- Flutter SDK 3.0+
- Conta TMDB (gratuita)

### Instalação

1. Clone o repositório
```bash
cd d:\PROJETOS_DEV\roleta_filmes
```

2. Configure a API Key TMDB
```dart
// lib/core/constants/api_constants.dart
static const String apiKey = 'SUA_CHAVE_AQUI';
```

3. Instale as dependências
```bash
flutter pub get
```

4. Execute o app
```bash
flutter run
```

## 📱 Screenshots

*Screenshots serão adicionados após primeira execução*

## 🔑 Configuração TMDB API

1. Acesse [themoviedb.org](https://www.themoviedb.org/)
2. Crie uma conta gratuita
3. Vá em Settings > API
4. Copie a "API Key (v3 auth)"
5. Cole em `lib/core/constants/api_constants.dart`

## 🌍 Idiomas Suportados

- 🇧🇷 Português (Brasil) - Padrão
- 🇺🇸 English (US)
- 🇪🇸 Español (España)

## 📄 Licença

MIT License - Veja [LICENSE](LICENSE) para detalhes.
