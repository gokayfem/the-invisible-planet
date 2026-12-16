#!/bin/bash
# Optional. The five cache files already contain everything needed to replay the film.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p data
get(){
 curl --fail --location --retry 3 --silent --show-error "$2" -o "data/$1.part"
 mv "data/$1.part" "data/$1"
}
get bar.xml 'https://www.ebi.ac.uk/europepmc/webservices/rest/PMC9626683/fullTextXML'
get ocean.txt 'https://doi.pangaea.de/10.1594/PANGAEA.926619?format=textfile'
get radar.csv 'https://raw.githubusercontent.com/aloftdata/case-study/master/data/bird-migration-altitude-profiles/bird-migration-altitude-profiles.csv'
get naus.txt 'https://geodesy.unr.edu/gps_timeseries/IGS20/tenv3/IGS20/NAUS.tenv3'
get land.zip 'https://naturalearth.s3.amazonaws.com/50m_physical/ne_50m_land.zip'
get rivers.zip 'https://naturalearth.s3.amazonaws.com/10m_physical/ne_10m_rivers_lake_centerlines.zip'
grep ' data/' SHA256SUMS | grep -v 'etopo.gz' | shasum -a 256 -c - || { echo 'Source bytes changed. Review the new files before rebuilding the fields.'; exit 1; }
