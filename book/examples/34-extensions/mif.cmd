dazzle -t mif -o backend.mif -d backend.dsl xml.dcl quay.xml && grep -A 3 '<Marker' backend.mif && grep -m 3 'TRNumColumns\|TRColumnGap\|TRColumnBalance' backend.mif
