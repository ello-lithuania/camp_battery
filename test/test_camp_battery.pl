:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(aggregate)).
:- use_module(library(camp_battery)).

:- begin_tests(camp_battery).
test(battery, Wh =:= 600) :- battery_wh(100, 12, 50, Wh).
test(load, Wh =:= 360) :- load_wh(load(fridge, 45, 8), Wh).
test(quantity, Wh =:= 40) :- load_wh(load(lamp, 5, 4, 2), Wh).
test(days, D =:= 1.5) :- battery_plan(600, [load(fridge,45,8),load(lamp,5,4,2)], P), D = P.days.
test(efficiency, U =:= 500) :- battery_plan(600, [load(x,50,8)], P, [efficiency(80)]), U = P.used_wh.
test(solar, D =:= 3) :- battery_plan(600, [load(x,50,8)], P, [solar_wh(200)]), D = P.days.
test(solar_covers, D == unlimited) :- battery_plan(600, [load(x,50,8)], P, [solar_wh(400)]), D = P.days.
test(no_loads, D == unlimited) :- battery_plan(600, [], P), D = P.days.
test(hours, error(_)) :- load_wh(load(x, 1, 25), _).
test(percent, error(domain_error(percentage, 120))) :- battery_wh(1, 12, 120, _).
test(bad_load, error(type_error(load, fridge))) :- load_wh(fridge, _).
:- end_tests(camp_battery).
