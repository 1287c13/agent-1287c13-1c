# Скиллы

## Что это и как работает

Скилл (Agent Skill) - каталог с файлом `SKILL.md`, у которого во frontmatter есть
`name` (совпадает с именем каталога) и `description`. Cline держит в контексте
только метаданные скиллов и подгружает `SKILL.md` целиком, когда скилл релевантен
задаче. Дополнительные файлы внутри каталога (`references/`, `scripts/`,
`*.json`) скилл читает сам по своим инструкциям.

Каталог: `.cline\skills\`. Количество: **208**.

## Источники (шесть вендорских наборов и один свой)

| Набор | Скиллов | Стиль имён |
|-------|---------|-----------|
| `cc-1c-skills` (Nikolay-Shirokov) | 81 | без префикса: `cf-edit`, `db-load-xml` |
| `cursor-1c-skills` (Desko77) | 120 | с префиксом `1c-*`: `1c-cf-edit`, `1c-config-router` |
| `Vanessa_for_AI` (andrejkaxz) | 2 | `vanessa-feature-authoring`, `vanessa-project-bootstrap` |
| `va-ai-autotests` (shevchenko-dl) | 1 | `va-scenario-generator` |
| `1c-mcp-toolkit` (ROCTUP) | 2 | `calling-1c-rest-api-via-curl`, `composing-1c-queries` |
| `product-analyst` | 1 | `product-analyst` |
| `skills-harness` (свой) | 2 | `vanessa-live-run` - слои и их подъем, предпосылки прогона, имена элементов формы, обязательные реквизиты, цена итерации; `skd-report-live-run` - отчет на СКД: где какое требование реализуется, типы полей и отборы, объединение веток, пустой период, стенд-двойник, прогон из кода и сверка собранного ERF |

Порядок применения - в `scripts\install-vendor-skills.ps1`. Поздний источник
перекрывает ранний при совпадении имени каталога; cursor-набор идёт последним.
Практически пересечение оказалось единственным: `composing-1c-queries`.

Исходные репозитории лежат в `skills-vendor\` (не в git, ставятся скриптом).
Свои скиллы лежат в `skills-harness\` и идут **в git**: это единственное место,
где правка скилла переживает пересборку.

## Точки входа по задачам

| Задача | Скилл |
|--------|-------|
| Не знаю, каким скиллом решать | `1c-config-router` |
| Проиндексировать конфигурацию для остальных валидаторов | `1c-config-index` |
| Объект метаданных: создать / разобрать / править | `meta-compile` / `meta-decompile` / `meta-edit`, `1c-meta-*` |
| Управляемая форма | `form-compile` / `form-edit` / `form-info` / `form-validate`, `1c-form-*` |
| Роль | `role-compile` / `role-edit` / `role-validate` |
| Схема компоновки данных | `skd-compile` / `skd-decompile` / `skd-edit` / `skd-validate` |
| Отчет на СКД: отборы, типы полей, объединение веток, проверка на данных | `skd-report-live-run` (свой) + `skd-*` и `epf-*` |
| Макет | `mxl-compile` / `mxl-decompile` / `mxl-validate` |
| Подсистема | `subsystem-compile` / `subsystem-edit` / `subsystem-validate` |
| XDTO-пакет | `xdto-compile` / `xdto-edit` / `xdto-validate` |
| Расширение конфигурации | `cfe-init` / `cfe-borrow` / `cfe-patch-method` / `cfe-validate`, `1c-cfe-full-cycle` |
| Внешняя обработка / отчёт | `epf-build` / `epf-init` / `epf-dump` / `erf-build` / `erf-dump` |
| База: список, создать, выгрузить, загрузить, обновить | `db-list` / `db-create` / `db-dump-xml` / `db-load-xml` / `db-update` |
| Запустить базу, поставить расширение в базу | `db-run`, `db-cfe-admin` |
| Хранилище конфигурации | `db-repo` |
| Веб-публикация базы | `web-publish` / `web-info` / `web-unpublish` / `web-stop` |
| Тест в браузере | `web-test`, `1c-web-test` |
| **Gherkin-сценарии и Vanessa** | `va-scenario-generator`, `vanessa-feature-authoring`, `vanessa-project-bootstrap`, `1c-vanessa-steps` |
| Валидация BSL офлайн | `1c-bsl-validate` |
| Ревью кода | `1c-code-review` |
| Справочник API БСП | `1c-bsp-api` |
| Прикладные сценарии БСП | `1c-ssl-patterns` |
| Справка по API платформы (скилл-обёртка) | `1c-platform-docs` |
| Справочник ЗУП | `zup-hr-api-reference` |
| Продуктовое ТЗ, требования | `product-analyst` |
| REST-зеркало 1C MCP Toolkit | `calling-1c-rest-api-via-curl` |
| Составление запросов 1С | `composing-1c-queries` |

Полный перечень: `Get-ChildItem .cline\skills -Directory | Select-Object Name`.

## Реестр по ролям задачи

Роль в задаче задает приоритетный слой и обязательные проверки, а не набор подключаемых
скиллов (`docs\03-prompt-contract.md`). Таблица ниже - что роль держит под рукой; у своих
скиллов назван путь, потому что они правятся в этом репозитории (`skills-harness\`).

| Роль | Скиллы-точки входа | Свой скилл роли |
|------|--------------------|-----------------|
| разработчик 1С (программист 1С) | `1c-config-router`, `meta-*` / `1c-meta-*`, `form-*` / `1c-form-*`, `role-*`, `skd-*`, `mxl-*`, `subsystem-*`, `xdto-*`, `epf-*` / `erf-*`, `cfe-*`, `db-load-xml` / `db-update`, `1c-bsl-validate`, `1c-code-review`, `composing-1c-queries`, `1c-query-optimization` | `skills-harness\skd-report-live-run\SKILL.md` - отчет на СКД: типы полей и отборы, объединение веток, пустой период, стенд-двойник, прогон из кода, сверка собранного ERF |
| тестировщик | `va-scenario-generator`, `vanessa-feature-authoring`, `vanessa-project-bootstrap`, `1c-vanessa-steps`, `web-test` | `skills-harness\vanessa-live-run\SKILL.md` - прогон сценария в живой базе, имена элементов формы, цена итерации |
| аналитик | `1c-config-router`, `meta-info` / `1c-meta-info`, `form-info`, `skd-info`, `1c-bsp-api`, `1c-ssl-patterns`, `zup-hr-api-reference`, `product-analyst` | нет |
| администратор | `db-list` / `db-create` / `db-dump-xml` / `db-dump-dt` / `db-load-dt` / `db-update`, `db-cfe-admin`, `db-repo`, `web-publish` / `web-unpublish` / `web-stop`, `1c-web-publish` | нет |
| инженер харнесса | `1c-platform-docs`, `calling-1c-rest-api-via-curl`, `powershell-windows`, `report-issue` | нет: работа идет по `.clinerules\50-harness.md` и `scripts\*` |

## Слой Gherkin / Vanessa (для задач автотестов)

Это отдельная ветка, заслуживающая внимания, потому что задачи вида «напиши
Gherkin-тест и запусти его в базе» закрываются именно ей.

| Скилл | Что внутри |
|-------|-----------|
| `va-scenario-generator` | генерация `.feature` под конкретную демо-базу; `erp-demo-notes.md` |
| `vanessa-feature-authoring` | каталог шагов, условные блоки, переменные, окна и ожидания, негативные сообщения, диагностика, UI-подтверждения |
| `vanessa-project-bootstrap` | чеклист подъёма Vanessa-проекта (`bootstrap-checklist.md`) |
| `1c-vanessa-steps` | библиотека шагов с индексом: `steps-library.json`, `indexer.py`, `search_steps.py`, `validate.py`, `semantic_matcher.py` - поиск и валидация шагов по каталогу, а не по памяти |
| `vanessa-live-run` (свой) | прогон в живой базе: подъем слоев, если инструмент молчит, предпосылки прогона, поле по типу реквизита, имена элементов из `Form.xml`, пустая табличная часть, обязательный реквизит, которого форма не подставила, порядок зависимых полей, формат `.feature` и валидатор, `-NoWait`/`-FreeToolkit`/`-ContinueOnError`/`-KillStale`, чтение вывода toolkit, разбор `status.txt`/jUnit/лога |

Благодаря `1c-vanessa-steps` шаги сценария берутся из JSON-каталога и проверяются
скриптом, а не сочиняются. Это ровно тот случай, когда скилл заменяет
«уверенное» выдумывание.

## Вендорские правила (не подключены постоянно)

`skills-vendor\cursor-1c-skills\rules\*.mdc` - 40 правил (стандарты BSL,
антипаттерны, требования EDT, транзакции и блокировки, оптимизация запросов, БСП,
безопасность git, кириллица в Windows и др.).

Они **намеренно не скопированы** в `.clinerules\`: Cline не поддерживает
`globs`/`alwaysApply` и подключил бы все 40 разом как постоянные - это сотни
килобайт в каждом запросе.

Правило работы: агент читает нужный `.mdc` **по одному под задачу**. Наиболее
употребимые:

| Файл | Когда нужен |
|------|-------------|
| `1c-coding-standards.mdc` | перед написанием BSL |
| `anti_patterns.mdc` | перед написанием BSL |
| `query-optimization-tips.mdc` | запросы к базе |
| `code-review-checklist.mdc` | ревью |
| `1c-cyrillic-windows.mdc` | кириллица в путях, запуск платформы |
| `testing-patterns.mdc` | автотесты |
| `1c-transactions-and-locks.mdc` | работа с транзакциями |
| `1c-extension-patterns.mdc` | расширения |
| `form_module_rules.mdc`, `forms_events.mdc` | модули форм |
| `text-formatting.mdc` | запрещённые символы в генерируемом тексте |

## Куда ставить свой скилл

`.cline\skills\` - каталог **сборки**: `scripts\install-vendor-skills.ps1` первым делом
делает `Remove-Item -Recurse` и собирает содержимое заново по карте источников `$sources`
внутри себя. Поэтому скилл, положенный в `.cline\skills\` руками, исчезнет при первом же
запуске скрипта.

Порядок добавления своего скилла:

1. завести каталог-источник в проекте, вне `.cline\skills\` - для этого харнесса это
   `skills-harness\` (он в git; первый такой скилл - `vanessa-live-run`);
2. добавить его в `$sources` файла `scripts\install-vendor-skills.ps1` с признаком
   `FromRoot = $true` (источник лежит в корне проекта, а не в `skills-vendor\`); порядок
   в карте задаёт приоритет, поздний источник перекрывает ранний при совпадении имени каталога.
   Тот же набор надо повторить в карте `$vendorSources` файла `scripts\check-docs.ps1` -
   иначе сверка числа скиллов даст расхождение;
3. у скилла во frontmatter `SKILL.md` поле `name` должно совпадать с именем каталога -
   это проверяет сам скрипт (несовпадение - код возврата 2);
4. прогнать `install-vendor-skills.ps1`, затем `scripts\check-docs.ps1`: второй сверяет
   число скиллов с той же картой источников.

Имя скилла модель видит целиком (тела `SKILL.md` не инжектируются), поэтому имя должно быть
самоописывающим: `va-scenario-generator`, а не `helper2`.

## Валидация набора

После сборки скрипт `install-vendor-skills.ps1` проверяет у каждого скилла, что
поле `name` во frontmatter совпадает с именем каталога. Несовпадение - код
возврата 2 и список проблемных скиллов.

Ручная проверка:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-vendor-skills.ps1
```
