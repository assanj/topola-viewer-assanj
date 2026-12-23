# GrandaFamilio — MkDocs-архив

Статическая копия содержимого старого DokuWiki
(<https://grandafamilio.ru/doku/doku.php?id=Персоны>), переведённая в
Markdown и собираемая через **MkDocs Material**.

На сайте доступна по адресу:
<https://assanj.github.io/topola-viewer-assanj/wiki/>

## Структура

```
mkdocs/
├── mkdocs.yml          # конфиг: тема, меню, разделы
├── requirements.txt    # mkdocs + mkdocs-material (версии)
├── README.md
└── docs/
    ├── index.md        # Главная (из страницы «Страницы» DokuWiki)
    ├── persons/        # Персоны
    │   ├── index.md    # список персон
    │   └── <slug>.md   # персональные страницы
    ├── memories/       # Воспоминания
    ├── locations/      # Локации
    ├── documents.md    # Документы (галерея)
    ├── about.md        # О нас
    └── assets/         # картинки (persons/, documents/, locations/), CSS, фавиконы
```

## Как править

- Текст — обычные Markdown-файлы в `docs/` (редактируй прямо на GitHub или
  локально).
- Новую страницу добавь в `nav:` в `mkdocs.yml` (иначе она не попадёт в меню).
- Картинки клади в `docs/assets/<раздел>/` и ссылайся относительным путём,
  например `![подпись](../assets/persons/photo.jpg)`.
  Размер можно задать так: `{ width="400" }` сразу после картинки.
- Внутренние ссылки — на `.md`-файлы: `[Имя](../persons/kazakov-stefan-sergeevich.md)`.
- Внешние ссылки — обычным Markdown: `[текст](https://...)`.
- Исходные страницы DokuWiki (для сверки) лежат локально в
  `.../grandafamilio.ru/doku/data/pages/`; конвертация сделана один раз,
  дальше правим Markdown.

## Локальный просмотр

```bash
cd mkdocs
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
mkdocs serve
# открыть http://localhost:8000/
```

Сборка статики:

```bash
mkdocs build            # результат в mkdocs/site/
```

## Деплой

Сайт собирается автоматически в GitHub Actions
(`.github/workflows/pages-grandafamilio.yml`): после `npm run build` workflow
выполняет

```bash
pip install -r mkdocs/requirements.txt
mkdocs build --config-file mkdocs/mkdocs.yml --site-dir dist/wiki
```

и публикует `dist/` вместе с `wiki/` в ветку `gh-pages`.
То есть достаточно закоммитить правки в `mkdocs/` в ветку `grandafamilio` и
запушить — сайт пересоберётся сам (или запустить workflow вручную).
