# Spec 007 (security review, findings 4 and 9): twenty-five uploads of one
# account at the same instant, each checking the policy of review-media in
# the transaction that writes the object. The brake holds: exactly 18 go up.
# Through the Storage API the check runs in a savepoint rolled back before
# the write, so there the brake is approximate (documented in the policy).
DIR="$WORK/13"
ME="$(ref client:11)"
for n in $(seq 1 25); do
  job "$DIR" "$n" "$ME" "insert into storage.objects (bucket_id, name, owner_id, metadata)
    values ('review-media', gen_random_uuid()::text || '.jpg', '$ME', '{\"mimetype\": \"image/jpeg\", \"size\": 10}') returning 'uploaded';"
done
race "$DIR"
check "25 uploads of one account at once: 18 go up" "$(count "$DIR" '^uploaded$')" 18
check "25 uploads of one account at once: 7 refused by the policy" "$(count "$DIR" 'row-level security')" 7
check "25 uploads of one account at once: 18 objects of hers" \
  "$(sql -c "select count(*) from storage.objects where bucket_id = 'review-media' and owner_id = '$ME'")" 18
sql -c "select set_config('storage.allow_delete_query', 'true', false); delete from storage.objects where owner_id = '$ME'" >/dev/null
