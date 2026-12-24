// The entry Visual Studio Code loads. It starts the language server and
// hands it the editor; everything the extension does is done by the server,
// which is written in Scaly (packages/dssslls).

const vscode = require('vscode');
const fs = require('fs');
const path = require('path');
const { LanguageClient } = require('vscode-languageclient/node');

let client;

// A package made for one system brings that system's programs along, in
// bin/ (tools/release-vsix.sh): the server and the engine that lie there are
// the ones started, unless the settings name another -- a setting left at
// its default, the program's bare name, means "the one that came with the
// extension, else the one on the PATH".
function program(context, name, setting) {
  if (setting && setting !== name) return setting;
  const brought = path.join(context.extensionPath, 'bin', process.platform === 'win32' ? name + '.exe' : name);
  if (!fs.existsSync(brought)) return name;
  // an archive may be unpacked without what marks a file as a program
  if (process.platform !== 'win32') try { fs.chmodSync(brought, 0o755); } catch { /* as it is, then */ }
  return brought;
}

// the settings as the server is told them
function settings(context) {
  const all = vscode.workspace.getConfiguration('dsssl');
  const told = {};
  for (const key of ['engine', 'document', 'declaration', 'stylesheet', 'catalogs', 'checkOnSave']) told[key] = all.get(key);
  told.engine = program(context, 'dazzle', told.engine);
  return told;
}

exports.activate = function (context) {
  const server = program(context, 'dssslls', vscode.workspace.getConfiguration('dsssl').get('server'));
  client = new LanguageClient('dsssl', 'DSSSL', { command: server }, {
    documentSelector: [{ language: 'dsssl' }],
    initializationOptions: settings(context),
    middleware: {
      // a command chosen from the palette is about the file one looks at
      executeCommand: (command, args, next) => {
        const editor = vscode.window.activeTextEditor;
        return next(command, args.length || !editor ? args : [editor.document.uri.toString()]);
      },
    },
  });
  context.subscriptions.push(vscode.commands.registerCommand('dsssl.restartServer', () => client.restart()));
  // a setting that changed is told as it was told at the start: with the
  // engine that came with the extension where none is named
  context.subscriptions.push(vscode.workspace.onDidChangeConfiguration(event => {
    if (event.affectsConfiguration('dsssl') && client.isRunning())
      client.sendNotification('workspace/didChangeConfiguration', { settings: { dsssl: settings(context) } });
  }));
  return client.start();
};

exports.deactivate = () => client && client.stop();
