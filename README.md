# Nexus Relatórios — PWA

App de relatórios de visitas técnicas às escolas (SEE-PB / GTECI). Funciona no navegador e instalado no celular (PWA), mesmo sem internet. Os dados ficam numa planilha Google e as fotos e assinaturas no Google Drive.

Endereço do app: https://barclaymedeirosnormando.github.io/nexus-relatorios/

## Como funciona

- **App** (`app/`): Flutter Web publicado no GitHub Pages. Guarda relatórios sem internet numa fila local (IndexedDB) e envia sozinho quando a conexão volta.
- **Backend** (`apps_script/Code.gs`): Web App do Google Apps Script. Grava na planilha "App Secretaria" e salva fotos e assinaturas na pasta `AppSecretaria_Fotos` do Drive. Versão atual: **3.2.5**.
- **Publicação do app** (`.github/workflows/deploy-web.yml`): a cada `git push` na branch `main`, o GitHub Actions compila o Flutter web e publica no GitHub Pages.

## Estrutura

| Pasta / arquivo | Conteúdo |
|---|---|
| `app/` | Projeto Flutter (`lib/`, `web/`, `assets/`, `pubspec.yaml`) |
| `app/lib/utils/pdf_generator.dart` | Geração do PDF (cabeçalho, observações, materiais, fotos em 2 colunas, assinaturas no fim) |
| `app/lib/utils/rich_markup.dart` e `widgets/rich_text_editor.dart` | Observações com negrito, itálico, sublinhado e marcadores (igual no PDF) |
| `app/lib/services/image_compress*.dart` | Converte as fotos para JPEG leve antes de enviar (HEIC de iPhone, fotos grandes) |
| `apps_script/Code.gs` | Backend (cole no editor do Apps Script e publique uma nova versão da implantação) |
| `docs/MIGRACAO.md` | Migração por fases, checklist de validação e rollback |
| `flutter_patches/` | Patch de referência do cliente do Apps Script (não faz parte do build) |

## Publicar mudanças

App (Flutter), dentro da pasta `app`:

```
flutter pub get
flutter analyze
```

Depois, na raiz do repositório:

```
git add .
git commit -m "mensagem"
git push
```

Confira o ✓ verde em Actions e atualize o app.

Backend: copie `apps_script/Code.gs` para o editor do Apps Script, salve, vá em Implantar → Gerenciar implantações → editar → Nova versão → Implantar. Confira abrindo a URL do Web App: deve mostrar `"backend":"3.2.5"`.

Se a versão do backend usar serviços novos, rode a função indicada no cabeçalho do `Code.gs` (por exemplo `autorizarServicos`) uma vez no editor para conceder a permissão.

## Segurança (opcional, desligada até ativar)

`ativarSeguranca` liga login com token (HMAC, 14 dias), filtro por técnico no servidor e senhas em hash; `desativarSeguranca` volta ao modo aberto; `migrarSenhasParaHash` converte as senhas antigas. Faça o piloto com alguns técnicos antes de ativar.

## Observações

- Fotos de iPhone (HEIC) são convertidas para JPEG no envio; o servidor também converte na hora do PDF, como segurança.
- Não versionar planilhas com dados de servidores nem URLs/IDs de produção (ver `.gitignore`).
