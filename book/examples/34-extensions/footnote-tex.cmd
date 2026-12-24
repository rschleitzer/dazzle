dazzle -t tex -o footnote.tex -d footnote.dsl xml.dcl story.xml && tr -d '%\n' < footnote.tex | grep -o 'seven.\{0,150\}'
