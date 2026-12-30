M=https://hecatombdatabases.s3.us-west-2.amazonaws.com/databases
D=/work/hecatomb_db
mkdir -p $D
for f in $(grep '^ - ' /opt/mm/root/envs/hecatomb/snakemake/config/dbFiles.yaml | sed 's/^ - //'); do
  mkdir -p $D/$(dirname $f)
  case $f in
    contaminants/*|host/human/*|host/virus_shred.fasta.gz) curl -sSf -o $D/$f $M/$f && echo "GOT $f";;
    *) [ -e $D/$f ] || { touch $D/$f; echo "$f" >> $D/PLACEHOLDER_FILES.txt; };;
  esac
done
echo DBDONE
