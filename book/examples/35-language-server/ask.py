#!/usr/bin/env python3
"""ask.py [-s SETTINGS] QUESTION FILE [PLACE [MORE]] -- one question to
the language server dssslls, asked as an editor asks it, and its answer in
plain lines.

  problems FILE           what the server says of the file
  complete FILE PLACE     what can be written at the place
  hover FILE PLACE        what the name at the place is
  signature FILE PLACE    what the call around the place takes
  definition FILE PLACE   where the name at the place is defined
  references FILE PLACE   where it is used
  rename FILE PLACE NAME  what would change if it had another name
  rules FILE ELEMENT      the rules written for an element
  files FILE              the files of the specification
  outline FILE            what the file defines
  indent FILE             the file as the server would indent it
  fixes FILE              what the server offers to do about its problems
  check FILE              the engine's own verdict (needs settings)

A PLACE is LINE:COLUMN, counted from 1, or a piece of the file's text:
the place is then at the end of its first occurrence. SETTINGS is a file
of JSON with the server's settings: document, declaration and the others."""
import json, os, pathlib, subprocess, sys

class Server:
    """The server as a process, and the framing of the protocol."""
    def __init__(self):
        self.process = subprocess.Popen(['dssslls'], stdin=subprocess.PIPE,
                                        stdout=subprocess.PIPE)
        self.last = 0
        self.problems = {}

    def send(self, message):
        message['jsonrpc'] = '2.0'
        body = json.dumps(message).encode()
        self.process.stdin.write(b'Content-Length: %d\r\n\r\n' % len(body) + body)
        self.process.stdin.flush()

    def read(self):
        length = 0
        while True:
            line = self.process.stdout.readline().strip()
            if not line: break
            if line.lower().startswith(b'content-length:'):
                length = int(line.split(b':')[1])
        return json.loads(self.process.stdout.read(length))

    def notify(self, method, params):
        self.send({'method': method, 'params': params})

    def request(self, method, params):
        self.last += 1
        self.send({'id': self.last, 'method': method, 'params': params})
        while True:
            message = self.read()
            if 'method' not in message and message.get('id') == self.last:
                if 'error' in message:
                    return {'refused': message['error']['message']}
                return message.get('result')
            if 'id' in message:                 # the server asks the editor
                self.send({'id': message['id'], 'result': None})
            elif message['method'] == 'textDocument/publishDiagnostics':
                self.problems[message['params']['uri']] = message['params']['diagnostics']

here = pathlib.Path('.').resolve()
def uri(name): return (here / name).as_uri()
def name_of(u): return os.path.relpath(u[len('file://'):], here)

def place(text, where):
    """LINE:COLUMN or a piece of text, as a position of the protocol."""
    if ':' in where and where.replace(':', '').isdigit():
        line, column = where.split(':')
        return {'line': int(line) - 1, 'character': int(column) - 1}
    at = text.index(where) + len(where)
    before = text[:at]
    return {'line': before.count('\n'), 'character': at - (before.rfind('\n') + 1)}

def spot(u, position):
    return '%s:%d:%d' % (name_of(u), position['line'] + 1, position['character'] + 1)

def applied(text, edits):
    """A text with the edits of the protocol made in it."""
    lines = text.split('\n')
    def offset(p): return sum(len(l) + 1 for l in lines[:p['line']]) + p['character']
    for e in sorted(edits, key=lambda e: offset(e['range']['start']), reverse=True):
        text = text[:offset(e['range']['start'])] + e['newText'] + text[offset(e['range']['end']):]
    return text

arguments = sys.argv[1:]
settings = {}
if arguments[:1] == ['-s']:
    settings = json.load(open(arguments[1]))
    arguments = arguments[2:]
if len(arguments) < 2: raise SystemExit(__doc__)
question, name, more = arguments[0], arguments[1], arguments[2:]
text = open(name).read()
server = Server()
server.request('initialize', {'processId': None, 'rootUri': here.as_uri(), 'capabilities': {},
                              'initializationOptions': settings})
server.notify('initialized', {})
document = {'uri': uri(name)}
server.notify('textDocument/didOpen',
              {'textDocument': dict(document, languageId='dsssl', version=1, text=text)})
at = {'textDocument': document}
if more and question not in ('rules',):
    at['position'] = place(text, more[0])
SEVERITY = {1: 'error', 2: 'warning', 3: 'information', 4: 'hint'}

def problems_of(u):
    server.request('textDocument/documentSymbol', {'textDocument': {'uri': u}})   # wait for the server
    return sorted(server.problems.get(u, []),
                  key=lambda d: (d['range']['start']['line'], d['range']['start']['character']))

if question == 'problems':
    for d in problems_of(uri(name)):
        print('%s: %s: %s' % (spot(uri(name), d['range']['start']), SEVERITY[d['severity']], d['message']))
elif question == 'complete':
    answer = server.request('textDocument/completion', at)
    items = answer['items'] if isinstance(answer, dict) else answer or []
    print(' '.join(item['label'] for item in items[:12]))
    if len(items) > 12: print('... %d in all' % len(items))
elif question == 'hover':
    answer = server.request('textDocument/hover', at)
    print(answer['contents']['value'] if answer else 'nothing')
elif question == 'signature':
    answer = server.request('textDocument/signatureHelp', at)
    for s in (answer or {}).get('signatures', []):
        print(s['label'])
        if s.get('documentation'): print(s['documentation'] if isinstance(s['documentation'], str) else s['documentation']['value'])
elif question in ('definition', 'references'):
    if question == 'references': at['context'] = {'includeDeclaration': False}
    answer = server.request('textDocument/' + question, at) or []
    for l in ([answer] if isinstance(answer, dict) else answer):
        print(spot(l['uri'], l['range']['start']))
elif question == 'rename':
    answer = server.request('textDocument/rename', dict(at, newName=more[1]))
    if 'refused' in answer: print('refused:', answer['refused'])
    for u, edits in sorted(answer.get('changes', {}).items()):
        for e in sorted(edits, key=lambda e: (e['range']['start']['line'], e['range']['start']['character'])):
            print('%s: %s' % (spot(u, e['range']['start']), e['newText']))
elif question == 'rules':
    for l in server.request('dsssl/rules', {'textDocument': document, 'name': more[0]}) or []:
        print(spot(l['uri'], l['range']['start']))
elif question == 'files':
    for f in server.request('dsssl/files', {'textDocument': document}) or []:
        print(name_of(f if isinstance(f, str) else f['uri']))
elif question == 'outline':
    def show(symbols, depth):
        for s in symbols:
            print('%s%s' % ('  ' * depth, s['name']))
            show(s.get('children', []), depth + 1)
    show(server.request('textDocument/documentSymbol', {'textDocument': document}) or [], 0)
elif question == 'indent':
    edits = server.request('textDocument/formatting',
                           {'textDocument': document, 'options': {'tabSize': 2, 'insertSpaces': True}})
    sys.stdout.write(applied(text, edits or []))
elif question == 'fixes':
    for d in problems_of(uri(name)):
        actions = server.request('textDocument/codeAction',
                                 {'textDocument': document, 'range': d['range'], 'context': {'diagnostics': [d]}})
        for a in actions or []:
            print('%s: %s' % (spot(uri(name), d['range']['start']), a['title']))
elif question == 'check':
    answer = server.request('workspace/executeCommand', {'command': 'dsssl.check', 'arguments': [uri(name)]})
    if isinstance(answer, dict) and 'refused' in answer: print('refused:', answer['refused'])
    for d in problems_of(uri(name)):
        print('%s: %s: %s%s' % (spot(uri(name), d['range']['start']), SEVERITY[d['severity']], d['message'],
                                 ' [%s]' % d['source'] if d.get('source') else ''))
else:
    raise SystemExit(__doc__)
server.request('shutdown', None)
server.notify('exit', None)
