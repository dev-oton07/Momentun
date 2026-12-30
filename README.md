# Momentum

Aplicativo de **lista de tarefas** feito em **Flutter**. O usuário se cadastra, entra com e-mail e senha, escolhe um dia no calendário e organiza as tarefas daquele dia: cria, conclui e acompanha as concluídas. Também é possível trocar o nome e a foto de perfil.

O app consome a **API Momentum** (Node.js + Express + SQL Server), mantida em um repositório separado: **API-MVC_Momentum**. O contrato dos endpoints está em `docs/API.md` naquele repositório.

## Funcionalidades

- Cadastro e login (autenticação por **token JWT**).
- Painel com **calendário horizontal** do mês atual.
- **Criar tarefa** (título e descrição) para o dia selecionado; ela vence às 23:59 desse dia.
- Lista de tarefas **pendentes** do dia, carregada da API já filtrada.
- **Concluir** tarefa e ver as **concluídas** do dia.
- **Editar perfil**: nome e foto.
- Mensagens de erro vindas da API (por exemplo, "E-mail já cadastrado") e volta automática ao login quando a sessão expira.

## Tecnologias

| Tecnologia | Uso |
|---|---|
| Flutter / Dart (SDK `^3.9`) | Interface e lógica do app |
| `http` | Chamadas à API REST |
| `intl` | Formatação de datas em português |
| `image_picker` | Escolha da foto de perfil |
| `flutter_test` | Testes automatizados |

## Conceitos aplicados

- Consumo de **API REST** com autenticação por **Bearer token**.
- Separação em camadas: telas (`*_page.dart`), modelos (`objects/`) e serviços (`services/`).
- Programação assíncrona com `async/await`, `Future` e `FutureBuilder`.
- **Formulários com validação** e tratamento de erros com uma exceção própria (`ApiException`).
- Datas: o app envia e recebe em **UTC** e exibe no horário local, calculando o início e o fim do dia do usuário.
- Estado simples com `StatefulWidget` e `setState`.
- Testes de unidade (modelos e cliente HTTP, com servidor simulado) e um teste de widget.

## Estrutura

```
.
├── README.md
└── ap_momentun/                 # Projeto Flutter
    ├── lib/
    │   ├── main.dart            # Ponto de entrada e tratamento de sessão expirada
    │   ├── login_page.dart, cadastro_page.dart, dashboard_page.dart
    │   ├── alterar_perfil.dart, calendario_horizontal.dart, create_reminder_dialog.dart
    │   ├── global.dart          # Cores do app
    │   ├── objects/             # Modelos: Usuario, ToDo
    │   └── services/            # api_service.dart (HTTP, token, erros), usuario_service.dart
    ├── test/                    # modelos_test, api_service_test, widget_test
    ├── android/ ios/ web/ ...   # Plataformas geradas pelo Flutter
    └── pubspec.yaml
```

## Requisitos

- Flutter instalado, com uma versão que inclua Dart 3.9 ou superior.
- A **API Momentum** em execução (veja o README do repositório dela), com o banco SQL Server configurado.

## Como executar

```bash
cd ap_momentun
flutter pub get
flutter run
```

Por padrão o app procura a API em `http://localhost:3000`. Para outro endereço, informe na execução:

```bash
# Emulador Android (10.0.2.2 é a máquina que roda o emulador)
flutter run --dart-define=API_URL=http://10.0.2.2:3000

# Celular físico na mesma rede (use o IP do computador que roda a API)
flutter run --dart-define=API_URL=http://192.168.0.10:3000
```

A comunicação por **HTTP sem criptografia** é liberada apenas nos builds de desenvolvimento (debug/profile no Android e rede local no iOS). Um build de release exigiria uma API com HTTPS.

A troca de foto de perfil usa um serviço externo de upload de imagens, que **não faz parte** deste projeto nem da API. O endereço pode ser alterado com `--dart-define=CLOUDINARY_PROXY_URL=...`. Sem esse serviço, o restante do app funciona normalmente.

## Testes

```bash
cd ap_momentun
flutter test
```

- `modelos_test.dart`: leitura do JSON da API e conversão de datas de UTC para o horário local.
- `api_service_test.dart`: envio do token, cálculo do intervalo do dia, mensagens de erro, sessão expirada e falha de conexão, usando um servidor HTTP simulado.
- `widget_test.dart`: o app abre na tela de login.

## Limitações conhecidas

- O token fica só em memória: ao fechar o app é preciso entrar de novo.
- O calendário mostra apenas os dias do **mês atual**.
- No diálogo de criar tarefa, hora, lembrete e prioridade ainda **não são enviados** à API (apenas título e descrição).
- Não há, na interface, edição, exclusão de tarefas nem troca de senha.
- A troca de foto depende de um serviço externo fora deste repositório.
- O app só funciona com a API disponível; não há modo offline.

## Possíveis melhorias

- Guardar a sessão com armazenamento seguro.
- Navegação entre meses no calendário.
- Integrar hora, lembrete e prioridade às tarefas (exige novos campos na API e no banco).
- Editar e excluir tarefas pela interface.
- Troca de senha e recuperação de conta.
- Testes de widget para o painel e o cadastro.

## Autor

Davi Oton
