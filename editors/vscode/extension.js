// The entry Visual Studio Code loads. It starts the language server and
// hands it the editor; everything the extension does is done by the server,
// which is written in Scaly (packages/dssslls).

const vscode = require('vscode');
const { LanguageClient } = require('vscode-languageclient/node');

let client;

exports.activate = function (context) {
  const settings = vscode.workspace.getConfiguration('dsssl');
  const options = {};
  for (const key of ['engine', 'document', 'declaration', 'stylesheet', 'catalogs', 'checkOnSave']) options[key] = settings.get(key);
  client = new LanguageClient('dsssl', 'DSSSL', { command: settings.get('server') || 'dssslls' }, {
    documentSelector: [{ language: 'dsssl' }],
    initializationOptions: options,
    synchronize: { configurationSection: 'dsssl' },
    middleware: {
      // a command chosen from the palette is about the file one looks at
      executeCommand: (command, args, next) => {
        const editor = vscode.window.activeTextEditor;
        return next(command, args.length || !editor ? args : [editor.document.uri.toString()]);
      },
    },
  });
  context.subscriptions.push(vscode.commands.registerCommand('dsssl.restartServer', () => client.restart()));
  return client.start();
};

exports.deactivate = () => client && client.stop();
