#!/bin/bash

for i in {1..10}
do
    echo "Motif $i"
    head -1 motifs/knownResults/known${i}.motif
    echo
done
