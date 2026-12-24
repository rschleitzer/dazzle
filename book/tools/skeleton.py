#!/usr/bin/env python3
# skeleton.py -- the chapters that are a title and an opening paragraph, and the master file;
# a chapter with a template in src/ is left alone
import os, textwrap
OUT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TUTORIAL = ['first-run', 'expressions', 'definitions', 'decisions', 'lists', 'quantities', 'tree',
            'rules', 'characteristics', 'sosofos', 'modes', 'stylesheet', 'first-transformation']

PARTS = [
 ('typesetting', 'Typesetting', [
  ('groves', 'Groves and Node Lists',
   """The tutorial treated the document as a tree of elements, attributes and characters. This chapter
   gives the whole picture: the grove as the standard defines it, with its classes of nodes and their
   properties, the entities, notations and declarations of a document as nodes, and named node lists. It
   goes through the procedures that work on node lists, from <code>node-property</code> to the set
   operations and <code>node-list-reduce</code>, says which of them are primitives of the engine and
   which are defined in its prolog, and shows how a stylesheet reads a second document with
   <code>sgml-parse</code>."""),
  ('processing', 'Rules and the Processing Model',
   """This chapter states exactly how a node finds its rule. It covers the patterns a rule may have,
   from a single name to a path with attribute and position qualifiers, the order of specificity among
   them, the rules for the root, for an ID and for everything else, and <code>next-match</code>, by
   which a rule hands on to the one it displaced. It then turns to what a rule returns: sosofos with
   labels, the ports of a flow object, and the procedures that process nodes."""),
  ('flow-objects', 'Flow Objects',
   """A survey of the flow object classes of the style language, grouped by what they are for: the
   sequences of pages and columns, displayed text, text in a line, tables, links and marginal matter,
   and mathematics. For each class the chapter says where it may stand, what it takes as content, which
   characteristics it has, and what the PDF backend makes of it. The chapter is the map for the more
   detailed ones that follow."""),
  ('paragraphs', 'Paragraphs and Lines',
   """How text becomes lines. The chapter covers the paragraph and its characteristics: quadding,
   indents and the space before and after, the height of a line and where its baseline lies, keeping
   lines and paragraphs together and breaking before them, widows and orphans, and the treatment of
   white space and line ends for running text and for text that is to stay as it was typed. It also
   treats what stands within a line: sequences, line fields, leaders, scores, boxes, rules, and text
   raised or lowered."""),
  ('pages', 'Pages',
   """How lines become pages. The chapter begins with the simple page sequence, its margins, headers
   and footers and the numbering of its pages, and continues with what goes beyond it in dazzle's PDF
   backend: page sequences set by page models with several regions and decoration areas, column sets,
   and included container areas of a fixed size whose content is cut off, reported as too much, or
   continued elsewhere. It says how the engine reports content that does not fit, and what the exit
   code of a run means."""),
  ('fonts', 'Fonts and Characters',
   """Where the glyphs come from. dazzle looks for a font family among the TrueType files of the
   system, or of the directories named in <code>DAZZLE_FONTS</code>, embeds what a document uses, and
   falls back to a usual face or to the standard fonts of PDF where a family is missing. The chapter
   explains the characteristics that select a font, what happens to characters a font does not have,
   kerning, the encoding of documents and of output, and the character properties of the expression
   language."""),
  ('tables', 'Tables',
   """Tables have the richest set of flow objects in the style language: the table itself, its parts,
   columns, rows and cells, and the borders between them. This chapter builds a table step by step,
   from rows and cells with fixed column widths to header rows that are repeated on the next page,
   spanned cells, backgrounds and borders, and shows how the common table models of XML document types
   are mapped onto it."""),
  ('numbering', 'Numbering, Cross-References and Contents',
   """A document numbers its chapters, sections, figures and notes, and refers to them from elsewhere.
   This chapter covers the procedures that count, such as <code>child-number</code>,
   <code>element-number</code> and the hierarchical numbers, and <code>format-number</code>, which
   writes a number in arabic or roman figures or in letters. It then treats references: links and their
   destinations, the page number of another element, a table of contents, and the outline of a PDF
   file, which dazzle builds from the headings of the document."""),
  ('graphics', 'Graphics and Mathematics',
   """Two kinds of content that are not running text. The first part of the chapter is about external
   graphics: JPEG and PNG images and SVG drawings, displayed or in a line, scaled to a size or to a
   largest width. The second part is about the mathematical flow objects, with which fractions,
   scripts and fences are set from the metrics of a font that has a table for mathematics."""),
  ('organising', 'Organising a Stylesheet',
   """The cookbook's stylesheet had 170 lines; the stylesheets for a document type such as DocBook
   have tens of thousands. This chapter is about the means to keep such a thing in order and to adapt
   it without editing it: specifications that use other specifications, parts of a stylesheet kept in
   files of their own, parameters and the conventions for naming them, variables defined on the command
   line, and the division of work between styles, procedures and modes."""),
  ('page-description', 'The Page Description',
   """Besides PDF, the backend that sets pages can write them as a page description
   (<option>-t canvas</option>): text a program reads to draw the pages itself, as dazzle's page in a
   web browser does. With <option>--origins</option> the description also says, for every line and
   every piece of text on a page, which element and which characters of the document it came from. This
   chapter documents the format and shows what an editor that works on the set page reads from it: the
   way from a point on the page to a character of the document, and back."""),
 ]),
 ('transformation', 'Transformation and Code Generation', [
  ('prototype', 'A Prototype, a Model and a Metamodel',
   """The first of three chapters that build a code generator from nothing, in steps that are each
   run. What is to be generated is written by hand first, with two instances that differ: the
   reference the generator will be held against. From it the chapter reads off what varies, writes
   that down as a model in XML, and develops the model's metamodel, a document type, one declaration
   at a time, with the parser saying after each what is still missing."""),
  ('template', 'From a Template to a Generator',
   """The generator itself, from a stylesheet that does nothing to one that writes every file of the
   reference. Each file enters it whole, as one string, and is cut open where something varies; a part
   that repeats is cut out, named, called for each node and brought back to its place as a
   <code>lambda</code> expression. After every step the generator is run and what it wrote is
   compared with the reference. The chapter meets quotation marks, backslashes and markup in a
   template, and ends with the generator writing the real files."""),
  ('extending', 'Extending the Model',
   """The first changes to a generator that works: new types, declared as an enumeration with a
   default, and a relationship between two records, written by hand in the reference first and then
   declared with <code>ID</code> and <code>IDREF</code>. The chapter shows the mistakes such changes
   bring, a type of the model that is no type of the target, a loop that runs over a new element, a
   filter that swallows what another file needed, and mends each in the generator."""),
  ('transform-backend', 'The Transformation Backend',
   """The reference for what the tutorial's last chapter introduced: the flow object classes of the
   backend chosen with <option>-t sgml</option> and <option>-t xml</option>, each with all its
   characteristics, namely elements, empty elements, document type declarations, processing
   instructions, entities and references to them, and formatting instructions. The chapter says
   exactly how text and attribute values are escaped, where the backend breaks its lines, and how the
   encoding of the output is chosen."""),
  ('files', 'Writing Files',
   """A generator of any size writes many files into a tree of directories. This chapter treats the
   <code>entity</code> flow object and dazzle's <code>directory</code>, how the names of files are
   computed from the document, and how the layout of a whole generated tree is laid down in one rule.
   It discusses what a generator should do about files it wrote in an earlier run and writes no more,
   and how generated and hand-written files live side by side."""),
  ('models', 'Models in XML',
   """The quality of a generator is decided by its model. This chapter is about designing one: what
   belongs in the model and what in the stylesheet, how a document type makes wrong models impossible to
   write, identifiers and references between the parts of a model, models in several files, and reading
   the model in the stylesheet through a small layer of procedures, so that the rules speak the
   language of the model and not that of the tree."""),
  ('generators', 'Generating Source Code',
   """The craft of making program text. The chapter covers building text from strings and from
   sosofos and when to prefer which, indentation, lists with separators, the conversion of names
   between the conventions of different languages, the escaping a target language asks for, and
   comments and documentation carried from the model into the code. Each technique is shown on a model
   that grows through the chapter, with a generator for more than one target language."""),
  ('patterns', 'Patterns from Real Generators',
   """What generators that are in daily use have in common. The chapter describes their recurring
   structure, a library of text helpers, a layer that reads the model, and a mode for each target, and
   the idioms that matter when a model has thousands of elements: which ways of filtering node lists
   and building strings stay fast, and which cost time or memory out of proportion. It closes with how
   a generator is tested: by comparing what it writes, byte for byte."""),
 ]),
 ('reference', 'Reference', [
  ('command-line', 'The Command Line',
   """Everything about calling <command>dazzle</command>: the options that choose the backend, the
   output file and the stylesheet, those that define variables and activate parts of a document, the
   options of the parser for catalogs, search directories, warnings and the form of error messages, and
   the environment variables that are read. The chapter explains how the parser finds the SGML
   declaration, the document type and the entities of a document, what a catalog is, and what the exit
   code of a run says."""),
  ('specifications', 'Stylesheets as Documents',
   """A stylesheet is an SGML document that conforms to the DSSSL architecture. This chapter describes
   that form in full: the document type of stylesheets, specifications and their bodies, external
   specifications and the <code>use</code> attribute, several specifications in one file and how one is
   chosen, entities for the parts of a large stylesheet, and the ways to keep the parser from taking
   code for markup. It also describes the prolog of definitions that dazzle reads before every
   stylesheet."""),
  ('backends', 'The Backends',
   """One section for each backend: the flow object tree, PDF, the page description, RTF, TeX, MIF,
   HTML, and SGML and XML. Each says how the backend is chosen, what it writes and where, which flow
   objects and characteristics it honours, and which characteristics of its own it adds. The PDF
   backend, which is dazzle's own and sets the pages itself, is described in the greatest detail,
   including what it does not yet set."""),
  ('conformance', 'dazzle and the Standard',
   """An account, clause by clause, of what dazzle implements of ISO/IEC 10179 and what it does not.
   It covers the expression language, with the forms and procedures that are missing or need the
   option for the full language, the query language, the style language with its flow object classes
   and characteristics, and the transformation language, which is not implemented. Where dazzle
   deliberately behaves as the engines before it did, although the standard says otherwise, the
   chapter says so."""),
  ('extensions', 'Extensions',
   """What dazzle has beyond the standard, in one place: the external procedures, among them
   <code>debug</code>, which the tutorial's workbench is built on; the flow object classes of the
   transformation backend and <code>directory</code>; the characteristics that individual backends
   add, such as the format of page numbers and the level of a heading; and the declarations for
   characters and languages. Each entry gives the public identifier by which the extension is declared
   in a stylesheet."""),
  ('language-server', 'Writing Stylesheets in an Editor',
   """dazzle comes with a language server for DSSSL, a program an editor starts and asks while a
   stylesheet is written. This chapter says what it reports as one types, what it completes, where it
   goes from a name, what it renames and indents, how it is told which document a stylesheet is for,
   and how an editor other than the one it has an extension for is set up to use it."""),
  ('browser', 'The Engine in a Web Page',
   """dazzle and its parser also run in a web browser, compiled to WebAssembly, on files that are
   held in the memory of the page. This chapter describes the two pages that come with dazzle, how
   the engine is built as a library and called for one run after another without being started anew,
   and the session, which keeps a set document so that a change to it (a key typed into a paragraph, a
   paragraph split) is set again in a fraction of the time of a whole run."""),
 ]),
]

APPENDICES = [
  ('appendix-procedures', 'The Procedures of the Expression Language',
   """An alphabetical list of the procedures and special forms a stylesheet can use, each with its
   arguments, its result and a line of description, and with a mark that says whether it is defined by
   the standard, needs the option for the full expression language, or is an extension."""),
  ('appendix-flow-objects', 'Flow Object Classes and Characteristics',
   """A table of every flow object class with the characteristics it accepts, and a table of every
   characteristic with its values, its initial value and whether it is inherited."""),
  ('appendix-messages', 'Messages',
   """The messages of the parser and of the engine that a stylesheet writer meets most often, each
   with what it means and what usually causes it, beginning with the ones the tutorial ran into on
   purpose."""),
  ('appendix-building', 'Installing, Building and Testing dazzle',
   """What a release of dazzle holds and how it is installed without building anything; how dazzle
   is built from its sources with the Scaly tools, for the command line and for the
   browser, and how its test suites are run: the comparison of every backend's output with that of the
   C++ original, the corpus of SGML documents for the parser, and the suites of the PDF backend. The
   examples of this book are one more suite, and the appendix says how to run them."""),
  ('appendix-heritage', 'From Jade to dazzle',
   """Where the program comes from: James Clark's SP and Jade, the first widely used implementation
   of DSSSL, their continuation by the OpenJade Project as OpenSP and OpenJade, and the port of both
   from C++ to Scaly that is dazzle, with the PDF backend it adds. The appendix lists what a user of
   OpenJade will find the same and what is different."""),
]

# What stands on the title page and on its back.
INFO = """  <info>
    <title>The dazzle Book</title>
    <subtitle>Typesetting and generating code with DSSSL</subtitle>
    <abstract>
      <para>dazzle is an engine for DSSSL, the Document Style Semantics and
        Specification Language of ISO/IEC 10179: it reads an SGML or XML
        document and a stylesheet and sets pages, or writes text. This
        book teaches the language from its first expression, describes
        typesetting and code generation with the engine as it is, and is
        the reference of its command line, its backends and what it has
        beyond the standard. Every command it shows was run, and is run
        again whenever the book is made.</para>
    </abstract>
    <legalnotice>
      <para>This book is a part of dazzle and is distributed with it,
        under the same licence: the short permissive one of its
        ancestors, which asks that the copyright notice be kept
        (<xref linkend="appendix-heritage-licence"/>). The file
        <filename>LICENSE</filename> of the repository has the
        text.</para>
      <para>The book is written in DocBook and was set by dazzle itself,
        with the dazy stylesheets for DocBook; the stylesheet it is set
        with lies beside its source.</para>
    </legalnotice>
  </info>"""

def clean(text):
    return textwrap.fill(' '.join(text.split()), 76, initial_indent='  ', subsequent_indent='    ')

# A chapter that has a template in src/ is written in full and made by
# build.py: it is not touched here.
def written(cid):
    return os.path.exists(f'{OUT}/src/{cid}.xml')

for part in PARTS:
    for cid, title, para in part[2]:
        if written(cid): continue
        open(f'{OUT}/chapters/{cid}.xml', 'w').write(
            f'<chapter xml:id="{cid}">\n  <title>{title}</title>\n\n  <para>{clean(para).strip()}</para>\n</chapter>\n')
for cid, title, para in APPENDICES:
    if written(cid): continue
    open(f'{OUT}/chapters/{cid}.xml', 'w').write(
        f'<appendix xml:id="{cid}">\n  <title>{title}</title>\n\n  <para>{clean(para).strip()}</para>\n</appendix>\n')

files = TUTORIAL + [c[0] for p in PARTS for c in p[2]] + [a[0] for a in APPENDICES]
m = ['<?xml version="1.0" encoding="UTF-8"?>',
     '<!DOCTYPE book PUBLIC "-//dazy//DTD DocBook V5.2.1-Based Variant dazy V1.0//EN"',
     '  "docbook/dazy.dtd" [']
for f in files:
    m.append(f'  <!ENTITY {f} SYSTEM "chapters/{f}.xml">')
m.append(']>')
m.append('<book xmlns="http://docbook.org/ns/docbook" version="5.2" xml:id="dazzle-book">')
m.append(INFO)
m.append('')
m.append('  <part xml:id="tutorial">')
m.append('    <title>A Tutorial</title>')
for f in TUTORIAL: m.append(f'    &{f};')
m.append('  </part>')
for pid, title, chapters in PARTS:
    m.append('')
    m.append(f'  <part xml:id="{pid}">')
    m.append(f'    <title>{title}</title>')
    for c in chapters: m.append(f'    &{c[0]};')
    m.append('  </part>')
m.append('')
for a in APPENDICES: m.append(f'  &{a[0]};')
m.append('')
m.append('  <index xml:id="index"/>')
m.append('')
m.append('</book>')
open(f'{OUT}/dazzle-book.xml', 'w').write('\n'.join(m) + '\n')
print(len(files), 'files')
