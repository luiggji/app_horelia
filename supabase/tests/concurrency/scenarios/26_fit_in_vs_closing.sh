# Spec 008: a fit-in sent while the salon is being closed, in both orders:
# never a confirmed time ahead in a closed salon (the salon FOR SHARE in the
# fit-in, as the booking of the app).
DIR="$WORK/26"
mkdir -p "$DIR"
setup8 s26-1
setup8 s26-2
DAY="$(sql -c 'select tests.agenda_day(3)')"
R1="$(record8 s26-1 'Dona Cida' '+5543982600001')"
R2="$(record8 s26-2 'Dona Cida' '+5543982600002')"
first16 "$(ref owner:s26-1)" "$(close16 "$(ref salon:s26-1)")" "$DIR/1a.out"
then16 "$(ref owner:s26-1)" "$(fit8 s26-1 "$R1" "$(lines escova ana s26-1)" "$DAY" '10:00' true "$(uuid8)")" "$DIR/1b.out"
wait "$FIRST_PID"
check "closing then fit-in: the fit-in is refused" "$(grep -c 'establishment_unavailable' "$DIR/1b.out" || true)" 1
check "closing then fit-in: nothing ahead in the closed salon" "$(booked_ahead "$(ref salon:s26-1)")" 0
first16 "$(ref owner:s26-2)" "$(fit8 s26-2 "$R2" "$(lines escova ana s26-2)" "$DAY" '10:00' true "$(uuid8)")" "$DIR/2a.out"
then16 "$(ref owner:s26-2)" "$(close16 "$(ref salon:s26-2)")" "$DIR/2b.out"
wait "$FIRST_PID"
check "fit-in then closing: the closing went through" "$(grep -c '^closed ' "$DIR/2b.out" || true)" 1
check "fit-in then closing: the closing cancelled the fit-in" "$(booked_ahead "$(ref salon:s26-2)")" 0
check "fit-in and closing: no deadlock" "$(no_deadlock "$DIR"/*.out)" 0
