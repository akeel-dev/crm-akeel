#!/bin/sh
# uso: run.sh ID 'Classe#metodo+metodo'   (a sabotagem já aplicada no clone)
ID=$1; T=$2
D=/private/tmp/claude-503/-Users-pedro/da136a33-1ef0-460f-8ed5-d78bece6fa3f/scratchpad/qa-1-03
cd $D/backend
git diff --stat > $D/logs/$ID.diffstat; git diff > $D/logs/$ID.diff
./mvnw -B test -Dtest="$T" -Dsurefire.failIfNoSpecifiedTests=false > $D/logs/$ID.log 2>&1
E=$?
grep -q "COMPILATION ERROR" $D/logs/$ID.log && echo "!! COMPILACAO QUEBRADA"
echo "== $ID exit=$E"; cat $D/logs/$ID.diffstat | tail -1
grep -E "Tests run:.*in br|^\[ERROR\]   [A-Za-z]|^\[ERROR\] [A-Za-z].*(Test\.|:[0-9]+ )|Tests run: [0-9]+, F.*$" $D/logs/$ID.log | grep -v "^\[INFO\] Tests run: [0-9]*, Failures: 0, Errors: 0, Skipped: 0$" | head -15
git checkout -q . && git clean -fdq src openapi && rm -rf target/classes target/test-classes
echo "status-after: [$(git status --short)]"
