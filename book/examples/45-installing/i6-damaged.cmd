for a in fetched/*.tar.gz; do echo more >> $a; done; sh at-home.sh --from fetched; find home -type f | sort
