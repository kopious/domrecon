#!/bin/sh
#
# NAME: dnsrecon.sh
#
# AUTH: JLONG
#
# DATE: 2025-11-13
#
# EXEC: dnsrecon.sh example.com
#
# This script is designed to run on Kali Linux with dnsrecon installed 
# for dependencies and requires init.sh from https://github.com/kopious/domrecon
# 
# dnsrecon.sh outputs to ~/recon/<domain>/dnsrecon.out and appends discovered
# subdomains to domains.txt for further analysis steps.
#

set -x

DOM=$1
DOM_DIR=~/recon/$DOM
DOM_FIL=$DOM_DIR/domains.txt
OUT_FIL=$DOM_DIR/dnsrecon.out
TMP_FIL=$DOM_DIR/dnsrecon.tmp

[[ -d ~/recon ]] || mkdir ~/recon 

[[ -d $DOM_DIR ]] || mkdir $DOM_DIR

[[ ! -f $DOM_FIL ]] && { echo -en "\n${DOM_FIL} does not exist.\n";exit 1; }

echo "processing ${DOM}" > $OUT_FIL

# Run dnsrecon with multiple enumeration types
# -t std: Standard enumeration (SOA, NS, A, AAAA, MX, TXT)
# -t rvl: Reverse lookup of IP ranges
# -t brt: Brute force subdomain enumeration
# -t srv: SRV record enumeration
# -t axfr: Zone transfer test

DNSRECON_DIR=~/git/dnsrecon

# Standard DNS enumeration
(cd $DNSRECON_DIR && uv run python -m dnsrecon -d $DOM -t std -j $TMP_FIL.std.json) >> $OUT_FIL 2>&1

# Zone transfer test
(cd $DNSRECON_DIR && uv run python -m dnsrecon -d $DOM -t axfr -j $TMP_FIL.axfr.json) >> $OUT_FIL 2>&1

# Brute force subdomain enumeration with common wordlist
# (cd $DNSRECON_DIR && uv run python -m dnsrecon -d $DOM -t brt -D /usr/share/wordlists/dnsrecon.txt -j $TMP_FIL.brt.json) >> $OUT_FIL 2>&1

# SRV record enumeration
(cd $DNSRECON_DIR && uv run python -m dnsrecon -d $DOM -t srv -j $TMP_FIL.srv.json) >> $OUT_FIL 2>&1

# Extract discovered subdomains from JSON output and append to domains.txt
for json_file in $TMP_FIL.*.json; do
    if [[ -f $json_file ]]; then
        # Extract domain names from JSON records
        # Look for "name" fields that contain subdomains
        grep -oP '"name":\s*"\K[^"]+' $json_file 2>/dev/null | \
            grep "$DOM" | \
            sort -u | \
            anew $DOM_FIL
    fi
done

# Also parse text output for any missed subdomains
grep -oE "[a-zA-Z0-9._-]+\.$DOM" $OUT_FIL 2>/dev/null | \
    sort -u | \
    anew $DOM_FIL

# Clean up temporary files
rm -f $TMP_FIL.*.json

echo "dnsrecon scan complete for ${DOM}" >> $OUT_FIL

exit 0
