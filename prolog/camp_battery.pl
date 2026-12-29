:- module(camp_battery,
          [ battery_wh/4,          % +AmpHours, +Volts, +UsablePercent, -Wh
            load_wh/2,             % +Load, -Wh
            battery_plan/3,        % +CapacityWh, +Loads, -Plan
            battery_plan/4         % +CapacityWh, +Loads, -Plan, +Options
          ]).
:- use_module(library(error)).
:- use_module(library(option)).

/** <module> Camping battery planner

A load is `load(Name, Watts, HoursPerDay)` or
`load(Name, Watts, HoursPerDay, Quantity)`. Hours are the hours the
appliance really draws power: a compressor fridge that runs a third of
the time counts as 8 hours, not 24.
*/

%!  battery_wh(+AmpHours, +Volts, +UsablePercent, -Wh) is det.
%
%   Usable energy of a battery in watt-hours.

battery_wh(AmpHours, Volts, Usable, Wh) :-
    must_be(number, AmpHours),
    must_be(number, Volts),
    must_be(number, Usable),
    check(AmpHours > 0, positive_capacity, AmpHours),
    check(Volts > 0, positive_voltage, Volts),
    check((Usable > 0, Usable =< 100), percentage, Usable),
    Wh is AmpHours*Volts*Usable/100.0.

%!  load_wh(+Load, -Wh) is det.
%
%   Energy that one load uses per day.

load_wh(load(Name, Watts, Hours), Wh) :-
    !,
    load_wh(load(Name, Watts, Hours, 1), Wh).
load_wh(load(_Name, Watts, Hours, Quantity), Wh) :-
    !,
    must_be(nonneg_number, Watts),
    must_be(between(0, 24), Hours),
    must_be(positive_integer, Quantity),
    Wh is float(Watts*Hours*Quantity).
load_wh(Load, _) :-
    type_error(load, Load).

%!  battery_plan(+CapacityWh, +Loads, -Plan) is det.
%!  battery_plan(+CapacityWh, +Loads, -Plan, +Options) is det.
%
%   Plan is a dict with the keys `capacity_wh`, `used_wh` (per day),
%   `net_wh` (after solar) and `days`. `days` is the atom `unlimited`
%   when solar covers the daily use. Options:
%
%     - efficiency(+Percent)
%       Efficiency of an inverter, default 100.
%     - solar_wh(+Wh)
%       Energy that solar panels bring per day, default 0.

battery_plan(Capacity, Loads, Plan) :-
    battery_plan(Capacity, Loads, Plan, []).

battery_plan(Capacity, Loads, Plan, Options) :-
    must_be(number, Capacity),
    check(Capacity > 0, positive_capacity, Capacity),
    must_be(list, Loads),
    option(efficiency(Efficiency), Options, 100),
    must_be(number, Efficiency),
    check((Efficiency > 0, Efficiency =< 100), percentage, Efficiency),
    option(solar_wh(Solar), Options, 0),
    must_be(nonneg_number, Solar),
    foldl(add_load, Loads, 0.0, Sum),
    Used is Sum*100/Efficiency,
    Net is Used-Solar,
    (   Net > 0
    ->  Days is Capacity/Net
    ;   Days = unlimited
    ),
    Plan = plan{capacity_wh:Capacity, used_wh:Used, net_wh:Net, days:Days}.

add_load(Load, Sum0, Sum) :-
    load_wh(Load, Wh),
    Sum is Sum0+Wh.

check(Goal, _, _) :-
    call(Goal),
    !.
check(_, Domain, Value) :-
    domain_error(Domain, Value).

:- multifile error:has_type/2.
error:has_type(nonneg_number, X) :-
    number(X),
    X >= 0.
