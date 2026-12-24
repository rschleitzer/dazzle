#!/usr/bin/env python3
"""lines.py -- what the language server dssslls says of every name the
engine told it: its line of description and, for a characteristic that
takes symbols, the symbols it offers. Written as lines of

    kind <TAB> name <TAB> symbols, separated by spaces <TAB> the line
    <TAB> what it calls the name

where kind is form, procedure, class or characteristic. The names come
from `dssslls --knowledge`; each is put into a small stylesheet at a place
where it is that kind of name, and the server is asked as an editor asks
it: with a hover, and with a completion behind the characteristic."""
import json, pathlib, subprocess

knowledge = json.loads(subprocess.run(['dssslls', '--knowledge'], stdout=subprocess.PIPE).stdout)

server = subprocess.Popen(['dssslls'], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
last = 0

def send(message):
    message['jsonrpc'] = '2.0'
    body = json.dumps(message).encode()
    server.stdin.write(b'Content-Length: %d\r\n\r\n' % len(body) + body)
    server.stdin.flush()

def request(method, params):
    global last
    last += 1
    send({'id': last, 'method': method, 'params': params})
    while True:
        length = 0
        while True:
            line = server.stdout.readline().strip()
            if not line: break
            if line.lower().startswith(b'content-length:'):
                length = int(line.split(b':')[1])
        message = json.loads(server.stdout.read(length))
        if 'method' not in message and message.get('id') == last:
            return message.get('result')
        if 'id' in message:
            send({'id': message['id'], 'result': None})

# every name once for each kind of thing it is, in a definition of its own
asked, lines = [], ['<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">']
def ask(kind, name, before, after):
    head = '(define (f%d) ' % len(asked)
    asked.append((kind, name, len(lines), len(head) + len(before) + 1))
    lines.append(head + before + name + after + ')')

# a characteristic is inherited, or one a class says is its own
own = {c: entry['name'] for entry in knowledge['names'] if 'class' in entry
       for c in entry['class']['characteristics']}

for entry in knowledge['names']:
    name = entry['name']
    if 'form' in entry: ask('form', name, '(', ')')
    if 'procedure' in entry: ask('procedure', name, '(', ')')
    if 'class' in entry: ask('class', name, '(make ', ')')
    if 'inherited' in entry:
        ask('characteristic', name, '(make paragraph ', ": ')")
    elif name in own:
        ask('characteristic', name, '(make %s ' % own[name], ": ')")

here = pathlib.Path('.').resolve()
document = {'uri': (here / 'names.dsl').as_uri()}
request('initialize', {'processId': None, 'rootUri': here.as_uri(), 'capabilities': {}})
send({'method': 'initialized', 'params': {}})
send({'method': 'textDocument/didOpen', 'params': {
    'textDocument': dict(document, languageId='dsssl', version=1, text='\n'.join(lines) + '\n')}})

def said_at(document, line, column):
    hover = request('textDocument/hover',
                    {'textDocument': document, 'position': {'line': line, 'character': column}})
    parts = hover['contents']['value'].split('\n\n') if hover else []
    called = parts[0].split(' \u2014 ', 1)[1] if parts and ' \u2014 ' in parts[0] else ''
    return (' '.join(parts[1].split()) if len(parts) > 1 else '', called.replace('`', ''))

# a form that stands only at the top of a specification is asked there,
# in a stylesheet of its own
def said_at_top(name):
    alone = {'uri': (here / ('form-%s.dsl' % len(name)) / name).as_uri()}
    send({'method': 'textDocument/didOpen', 'params': {
        'textDocument': dict(alone, languageId='dsssl', version=1, text=lines[0] + '\n(' + name + ')\n')}})
    said, called = said_at(alone, 1, 2)
    send({'method': 'textDocument/didClose', 'params': {'textDocument': alone}})
    return said, called

for kind, name, line, column in asked:
    said, called = said_at(document, line, column)
    if kind == 'form' and not said:
        said, called = said_at_top(name)
    symbols = []
    if kind == 'characteristic':
        offered = request('textDocument/completion',
                          {'textDocument': document,
                           'position': {'line': line, 'character': column + len(name) + 2}})
        items = offered['items'] if isinstance(offered, dict) else offered or []
        for item in items:
            if not item['label'].startswith("'") and item['label'] != '#f' and item['label'] != '#t': break
            symbols.append(item['label'].lstrip("'"))
    print('%s\t%s\t%s\t%s\t%s' % (kind, name, ' '.join(symbols), said, called))

request('shutdown', None)
send({'method': 'exit', 'params': None})
