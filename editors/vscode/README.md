# DSSSL for Visual Studio Code

DSSSL stylesheets as dazzle reads them. The extension is a manifest, a
grammar for colouring before the server has answered, and an entry of some
thirty lines that starts the language server; the server, `dssslls`, is a
program of this repository written in Scaly (`packages/dssslls`) and does
everything else. Any editor that speaks the Language Server Protocol can
start it the same way.

## What it needs

- `dssslls` and, for checking and building, `dazzle`: on the PATH, or named
  in the settings `dsssl.server` and `dsssl.engine`.
- `vscode-languageclient` beside the entry: `npm ci` in this directory
  fetches it and what it needs, eight packages from the npm registry, each
  as `package-lock.json` pins it.

## Trying it from the checkout

    scaly build packages/dssslls/0.1.0/programs/dssslls.scaly --release -o ~/bin/dssslls
    (cd editors/vscode && npm ci) && code --extensionDevelopmentPath=$PWD/editors/vscode <a directory with a stylesheet>

## Settings

`dsssl.document` and `dsssl.declaration` name the document the stylesheet is
for and the SGML declaration read before it (for XML `xml.dcl`); with them
the engine is run when a file is saved, what it says is shown at its places,
and the element and attribute names of the document type are offered and
checked. `dsssl.stylesheet` names the main file where a file that is taken
in by another does not find it itself, `dsssl.catalogs` more catalogs.

## A task

The problem matcher `$dazzle` reads the engine's messages:

    { "label": "pdf", "type": "shell",
      "command": "dazzle -t pdf -o book.pdf -d book.dsl xml.dcl book.xml",
      "problemMatcher": "$dazzle" }

## A package

`npx @vscode/vsce package` in this directory writes `dsssl-<version>.vsix`,
which `code --install-extension` takes. The server is not in it: it is built
for the machine it runs on. `tests/lsp/vscode.sh` runs the extension in a
Visual Studio Code named to it, with a profile of its own.
