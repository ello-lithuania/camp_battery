# camp_battery

How many days a leisure battery or a power station runs a fridge, lamps and chargers, with optional solar input. A pack for SWI-Prolog 9, without dependencies.

```
?- pack_install(camp_battery).
?- use_module(library(camp_battery)).
?- battery_wh(100, 12, 50, Wh),
   battery_plan(Wh, [load(fridge,45,8), load(lamp,5,4,2)], Plan).
Wh = 600.0,
Plan = plan{capacity_wh:600.0, days:1.5, net_wh:400.0, used_wh:400.0}.
```

Every exported predicate is documented in the source with PlDoc. Run the
tests with `swipl -p library=prolog -g run_tests -t halt test/test_camp_battery.pl`.

Made by [aktyviam.lt](https://aktyviam.lt/) with the help of AI (Claude) and covered by unit tests.

License: BSD-2-Clause, see [LICENSE](LICENSE).
