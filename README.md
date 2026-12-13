# petstore-robotframework

[![Robot Framework tests](https://github.com/haithamcz/petstore-robotframework/actions/workflows/tests.yml/badge.svg)](https://github.com/haithamcz/petstore-robotframework/actions/workflows/tests.yml)

API and web acceptance tests for the [Petstore demo app](https://github.com/ace-study-group/assignment-qa),
written with Robot Framework in Given/When/Then style. Each test is named after the user story and acceptance
criterion it covers ([user stories and Definition of Done](https://github.com/ace-study-group/assignment-qa/blob/master/assignment/USER-STORIES.md)).

## Tech stack

| Tool                         | Version |
|------------------------------|---------|
| Python                       | 3.10+   |
| Robot Framework              | 7.5.1   |
| SeleniumLibrary              | 6.9.0   |
| RequestsLibrary              | 0.9.7   |
| Node.js (to run the app)     | 20+     |

## Setup

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

Google Chrome must be installed. Selenium Manager downloads a matching ChromeDriver automatically.

## Running the app under test

```bash
app/start-petstore.sh
```

This clones the app at a pinned commit, bundles its front end and serves it on http://localhost:3000.
The original app was built for Node 6 with Grunt and PhantomJS, which no longer install, so the script builds
the same front-end code with current Browserify and serves it with json-server, using the app's own routes and
data. Leave it running in its own terminal.

## Running the tests

```bash
robot --outputdir results testcases                                      # everything, visible browser
robot --outputdir results --variable HEADLESS:True testcases             # headless
robot --outputdir results testcases/api                                  # API tests only
robot --outputdir results --variable WIDTH:412 --variable HEIGHT:915 testcases/web   # small screen
robot --outputdir results --variable BROWSER:firefox testcases/web       # Firefox
robot --outputdir results --skiponfailure known-issue testcases          # as CI runs them
```

Open `results/report.html` or `results/log.html` for the results. The log includes screenshots of failures.

**The tests delete all pets at the start and end of each suite**, so each run starts from a known state.
Don't run them against an environment whose data you want to keep.

## Test design

`testcases/` contains the test suites:
- `api/api_tests.robot`: CRUD tests for US05 (REST API): list, get by id, create, update, delete, including 404 cases.
- `web/web_uitests.robot`: UI tests for US01 to US04: banner date, a 100-pet list loading in under 2 seconds,
  creating pets with the mouse and the keyboard, keyboard accessibility, and inline editing.

`keywords/` holds the user keywords the tests are written in:
- `api/pets_api.resource`: API requests, assertions and test-data helpers (RequestsLibrary).
- `web/browser.resource`: browser start-up (headless option, window size).
- `web/home_page.resource`: page keywords, worded to match the acceptance criteria.
- `web/locators.resource`: all locators in one place.

`resources/` holds the configuration and test data:
- `config.resource`: URL, browser, headless and window size. Override any of them with `--variable`.
- `test_data.resource`: test data.

## Known issues in the app

Two acceptance criteria fail because of real defects in the app. Those tests are tagged `known-issue` and CI runs
with `--skiponfailure known-issue`, so they show as **skipped** with the reason, rather than failing the build.
If a defect is fixed, the test passes and shows as passed.

- **US01_BannerBackgroundIsBlack**: the banner background is `rgb(51, 51, 51)`, not black.
- **US03_Mandatory_Fields_Check**: a pet can be created with an empty name and status; no "required" message appears.

Some criteria can't be automated meaningfully, for example the exact on-screen position of the date in US01.

## CI

GitHub Actions starts the app, then runs:
1. All API and web tests at desktop size.
2. The web tests again at 412×915, for the small-screen requirement in the Definition of Done.

The Robot reports and the app log are uploaded as the `robot-results` artifact.
