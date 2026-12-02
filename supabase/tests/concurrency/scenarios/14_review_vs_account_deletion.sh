# Spec 007 (security review, finding 9): five rounds, each with a client
# sending the review of a completed visit, with a photo, while her account is
# deleted, at the same instant. The end is always one of two: the review
# went first and stays as "Cliente da Horélia", without her account, without
# photos, with the files on their way out; or the deletion went first and the
# send is refused with account_deleted. Never a review, a photo or a
# declaration still tied to the deleted account.
for round in $(seq 1 5); do
  DIR="$WORK/14-$round"
  ME="$(ref "client:$((round + 5))")"
  PHOTO="$(sql -c "select gen_random_uuid()")"
  VISIT="$(sql -c "select tests.add_appointment('$ME', '$(rec bianca a)',
    tests.at(private.local_date(now(), 'America/Sao_Paulo') - 3, (time '08:00' + make_interval(hours => $round))), null, null, 'completed')")"
  sql >/dev/null <<SQL
insert into storage.objects (bucket_id, name, owner_id, metadata)
select 'review-media', '$PHOTO' || x, '$ME', '{"mimetype": "image/jpeg", "size": 1000}' from unnest(array['.jpg', '.sm.jpg']) as x;
SQL
  job "$DIR" 1 "$ME" "select public.submit_review('$VISIT', 5, '{}', null,
    jsonb_build_array(jsonb_build_object('path', '$PHOTO.jpg', 'width', 100, 'height', 100)), true, gen_random_uuid());"
  # Later rounds start the deletion a little later, so both orders happen.
  job "$DIR" 2 "$ME" "reset role; select pg_sleep(0.1 * ($round - 1)); select private.erase_account('$ME', 'admin');"
  race "$DIR"
  STATE="$(sql -c "select (select deleted_at is not null from public.profiles where id = '$ME')
    || ':' || coalesce((select r.author_name || '/' || coalesce(r.author_profile_id::text, 'none') from public.reviews r where r.appointment_id = '$VISIT'), 'no review')
    || ':' || (select count(*) from public.review_photos p join public.reviews r on r.id = p.review_id where r.appointment_id = '$VISIT')
    || ':' || (select count(*) from public.review_photo_authorizations where declared_by = '$ME')")"
  SENT="$(count "$DIR" '"author_name"')"
  REFUSED="$(count "$DIR" 'account_deleted')"
  if { [ "$STATE" = "true:Cliente da Horélia/none:0:0" ] && [ "$SENT" = 1 ]; } \
    || { [ "$STATE" = "true:no review:0:0" ] && [ "$REFUSED" = 1 ]; }; then
    check "round $round, review against the deletion of the account: a consistent end ($STATE)" ok ok
  else
    check "round $round, review against the deletion of the account: a consistent end" "$STATE sent=$SENT refused=$REFUSED" "consistent"
  fi
  # The queue and the retired names of the run go too (cleanup.psql does not
  # know file names).
  sql -c "select set_config('storage.allow_delete_query', 'true', false); delete from storage.objects where owner_id = '$ME';
    delete from private.review_media_purges where name like '$PHOTO%'; delete from private.review_media_retired_names where name like '$PHOTO%'" >/dev/null
done
