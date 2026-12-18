#!/bin/bash

cd "$(dirname "$(readlink -f "$0")")"       # work from this directory, wherever it is called from

submissionFile=myCondor.job
runLists=fileLists/inputDSTlists.txt        # one line per run, written by getFiles.sh

[ -r ${runLists} ] || { echo "${runLists} not found, run ./getFiles.sh first"; exit 1; }
mkdir -p log root

for runList in $(cat ${runLists})
do
  echo "Submitting ${runList}"
  # a run made with getFiles.sh --pair-type has "list1,list2" on every line: two lists per job
  if head -n 1 "${runList}" 2>/dev/null | grep -q ","; then queueVars="dstList,dstList2"; else queueVars="dstList"; fi
  sed -i -e "s|^Queue.*|Queue ${queueVars} from ${runList}|" ${submissionFile}
  condor_submit ${submissionFile}
done
