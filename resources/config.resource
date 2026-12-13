*** Settings ***
Documentation    Environment settings. Override any of them on the command line,
...              e.g. robot --variable BROWSER:firefox --variable HEADLESS:True --variable WIDTH:400 testcases


*** Variables ***
${URL}          http://localhost:3000/
${API_URL}      http://localhost:3000
${BROWSER}      chrome
${HEADLESS}     ${False}
# Window size for the web tests. Use WIDTH:400 to check the small-screen requirement.
${WIDTH}        1920
${HEIGHT}       1080
