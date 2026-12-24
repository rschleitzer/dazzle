# DSSSL for Visual Studio Code

DSSSL stylesheets as dazzle reads them. The extension is a manifest, a
grammar for colouring before the server has answered, and an entry of some
thirty lines that starts the language server; the server, `dssslls`, is a
program of this repository written in Scaly (`packages/dssslls`) and does
everything else. Any editor that speaks the Language Server Protocol can
start it the same way.

## Installing it

A [release](https://github.com/rschleitzer/dazzle/releases) of dazzle has
the extension as a package for each system, with the language server and
the engine of that system in it:

    code --install-extension dsssl-<version>-<target>.vsix

`<target>` is `darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`,
`win32-x64` or `win32-arm64`. Nothing else is needed. `dsssl-<version>.vsix`
is the package without a program, for any other system: it starts the
`dssslls` and the `dazzle` of the PATH. The programs are not signed; the
README of the repository says under "Install" what that means.

## What it needs

- `dssslls` and, for checking and building, `dazzle`: the ones a package
  for a system brought along in `bin/`, else those on the PATH -- or
  whatever the settings `dsssl.server` and `dsssl.engine` name.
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
checked. A package for one system brings `xml.dcl` along, and that one is
read before a document whose name ends in `.xml` where no declaration is
named, and where an `xml.dcl` is named that the folder has not -- so an XML
document needs nothing beside it; a declaration of the folder goes before
it. `dsssl.stylesheet` names the main file where a file that is taken
in by another does not find it itself, `dsssl.catalogs` more catalogs.

## A task

The problem matcher `$dazzle` reads the engine's messages:

    { "label": "pdf", "type": "shell",
      "command": "dazzle -t pdf -o book.pdf -d book.dsl xml.dcl book.xml",
      "problemMatcher": "$dazzle" }

## A package

`npx @vscode/vsce package` in this directory writes `dsssl-<version>.vsix`,
which `code --install-extension` takes. The server is not in it: it is built
for the machine it runs on. `tools/release-vsix.sh` writes the packages of a
release: for each archive of the programs that lies in a directory, one with
`--target` and that archive's `dssslls`, `dazzle` and `xml.dcl` in `bin/`. `tests/lsp/vscode.sh` runs the extension in a
Visual Studio Code named to it, with a profile of its own.
