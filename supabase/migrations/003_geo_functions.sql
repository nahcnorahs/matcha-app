create or replace function spots_within_radius(lat float, lng float, radius_m float)
returns setof spots as $$
  select * from spots
  where st_dwithin(location, st_point(lng, lat)::geography, radius_m)
  and verified = true
  order by st_distance(location, st_point(lng, lat)::geography);
$$ language sql;
