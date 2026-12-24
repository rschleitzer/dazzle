// Run inside a Visual Studio Code that was started with the extension of
// editors/vscode and a copy of tests/lsp/data as its folder (vscode.sh): the
// editor's own commands ask the extension what a reader of a stylesheet asks.
// What was found is written to the file DSSSL_VSCODE_OUT names.

const vscode = require('vscode');
const fs = require('fs');
const path = require('path');

exports.run = async function () {
  const failed = [];
  let checks = 0;
  const check = (name, ok, detail) => { checks++; if (!ok) failed.push(name + ': ' + JSON.stringify(detail)); };
  const folder = vscode.workspace.workspaceFolders[0].uri.fsPath;
  const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
  const ask = (command, ...args) => vscode.commands.executeCommand(command, ...args);
  const problemsOf = async (uri, wanted) => {
    let problems = vscode.languages.getDiagnostics(uri);
    for (let i = 0; i < 150 && problems.length !== wanted; i++) { await sleep(100); problems = vscode.languages.getDiagnostics(uri); }
    return problems;
  };
  try {
    const main = await vscode.workspace.openTextDocument(path.join(folder, 'main.dsl'));
    await vscode.window.showTextDocument(main);
    check('a .dsl file is a DSSSL file', main.languageId === 'dsssl', main.languageId);
    const extension = vscode.extensions.all.find(e => e.packageJSON.name === 'dsssl' && e.packageJSON.main === './extension.js');
    check('the extension is there', !!extension);
    await extension.activate();
    const rules = await vscode.workspace.openTextDocument(path.join(folder, 'rules.dsl'));
    await vscode.window.showTextDocument(rules);
    const text = rules.getText();
    const at = (what, into = 0) => rules.positionAt(text.indexOf(what) + into);

    // a name broken and mended: the problem comes and goes
    const letter = new vscode.Range(at('(library-space)', 5), at('(library-space)', 6));
    let edit = new vscode.WorkspaceEdit();
    edit.replace(rules.uri, letter, 'x');
    await vscode.workspace.applyEdit(edit);
    let problems = await problemsOf(rules.uri, 1);
    check('a name nothing defines is a problem as it is typed', problems.length === 1 && problems[0].code === 'unknown-name'
      && problems[0].severity === vscode.DiagnosticSeverity.Error && problems[0].range.start.line === 10, problems);
    const fixes = await ask('vscode.executeCodeActionProvider', rules.uri, problems[0].range);
    check('a fix is offered', (fixes || []).some(f => /^Define "librxry-space"/.test(f.title)), (fixes || []).map(f => f.title));
    edit = new vscode.WorkspaceEdit();
    edit.replace(rules.uri, letter, 'a');
    await vscode.workspace.applyEdit(edit);
    problems = await problemsOf(rules.uri, 0);
    check('mended, the problem is gone', problems.length === 0, problems);

    const call = at('(heading-size 1)', 3);
    const hover = await ask('vscode.executeHoverProvider', rules.uri, call);
    check('hover', hover.length === 1 && /\(define \(heading-size level\)/.test(hover[0].contents[0].value), hover);
    const definitions = await ask('vscode.executeDefinitionProvider', rules.uri, call);
    check('the definition in another file', definitions.length === 1 && path.basename((definitions[0].uri || definitions[0].targetUri).fsPath) === 'main.dsl', definitions);
    const references = await ask('vscode.executeReferenceProvider', rules.uri, call);
    check('references', references.length === 2, references.length);
    const offered = await ask('vscode.executeCompletionItemProvider', rules.uri, at('(make paragraph', 6));
    const labels = offered.items.map(i => i.label.label || i.label);
    check('completion after make: the classes', labels.includes('paragraph') && labels.includes('simple-page-sequence') && !labels.includes('car'), labels.slice(0, 6));
    const help = await ask('vscode.executeSignatureHelpProvider', rules.uri, at('(heading-size 1)', 14));
    check('the arguments of a call', help && help.signatures[0].label === '(heading-size level)', help);
    const outline = await ask('vscode.executeDocumentSymbolProvider', rules.uri);
    check('the outline', outline.map(s => s.name).join(' | ') === 'element title | element (doc p) | mode plain' && outline[2].children[0].name === 'element em', outline.map(s => s.name));
    const legend = await ask('vscode.provideDocumentSemanticTokensLegend', rules.uri);
    const tokens = await ask('vscode.provideDocumentSemanticTokens', rules.uri);
    check('names by meaning', legend.tokenTypes.includes('class') && tokens.data.length >= 100, [legend.tokenTypes, tokens.data.length]);
    const indented = await ask('vscode.executeFormatDocumentProvider', rules.uri, { tabSize: 2, insertSpaces: true });
    check('a file as it should be is not indented otherwise', (indented || []).length === 0, indented);
    const renamed = await ask('vscode.executeDocumentRenameProvider', rules.uri, call, 'size-of-heading');
    check('renaming reaches both files', renamed.entries().map(([uri, edits]) => path.basename(uri.fsPath) + ' ' + edits.length).sort().join(', ') === 'main.dsl 1, rules.dsl 1', renamed.entries().length);
    const folds = await ask('vscode.executeFoldingRangeProvider', rules.uri);
    check('folding', folds.length >= 4, folds.length);
    const items = await ask('vscode.prepareCallHierarchy', rules.uri, call);
    const callers = await ask('vscode.provideIncomingCalls', items[0]);
    check('who calls a procedure', items.length === 1 && callers.length === 1 && callers[0].from.name === 'element title', [items, callers]);
    const found = await ask('vscode.executeWorkspaceSymbolProvider', 'library');
    check('a definition found by its name', found.some(s => s.name === 'library-space'), found.map(s => s.name));

    const commands = await vscode.commands.getCommands(true);
    for (const command of ['dsssl.check', 'dsssl.buildPdf', 'dsssl.buildFot', 'dsssl.restartServer']) check('the command ' + command, commands.includes(command));
    if (process.env.DSSSL_VSCODE_ENGINE) {
      await vscode.window.showTextDocument(main);
      const said = await ask('dsssl.buildPdf');
      check('the PDF built from the editor', /written: /.test(said) && /the engine said nothing/.test(said) && fs.existsSync(path.join(folder, 'main.dsl.pdf')), said);
    }
  } catch (error) {
    failed.push('stopped: ' + String(error && error.stack || error));
  }
  fs.writeFileSync(process.env.DSSSL_VSCODE_OUT, failed.length
    ? `dssslls-vscode: FAIL (${failed.length} of ${checks} checks)\n` + failed.map(f => '  ' + f.slice(0, 600)).join('\n') + '\n'
    : `dssslls-vscode: PASS (${checks} checks in Visual Studio Code ${vscode.version}: the extension starts the server; problems as they are typed and a fix, hover, definition, references, completion, the arguments of a call, the outline, names by meaning, indentation, renaming, folding, calls, symbols, and the commands)\n`);
  if (failed.length) throw new Error('checks failed');
};
