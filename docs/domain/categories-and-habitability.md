# Categories and habitability

This is the business logic of the app, explained for someone who is not an astronomer (that is, me):
what each label in the list means, where each number comes from, and who says so.

Two things before starting:

- **"Potentially habitable" doesn't mean that there is water or life.** It means that, with its size
  and the light it gets, the planet *could* have liquid water on its surface. Nobody has confirmed it
  on any of them.
- **NASA doesn't tell us whether a planet is habitable.** The table we download has no such column. We
  work it out ourselves, with NASA's data and the limits that other scientists published.

The rules are in [`planet.dart`](../../lib/planets/models/planet.dart) and the numbers in
[`constants.dart`](../../lib/planets/constants.dart).

## The basics: almost everything is compared with Earth

| Data | What it is | Reference | In the code |
|---|---|---|---|
| Radius | The size. A planet of 2 is twice as wide as Earth | Earth = 1 | `radiusInEarths` |
| Starlight | How much light it gets from its star. With 0.5 it gets half of what we get | Earth = 1 | `starlightInEarths` |
| Star temperature | How hot the star is, not the planet. The coldest ones are red | Sun = 5780 K | `starTemperatureInKelvin` |

Starlight depends on how bright the star is and how close the planet is to it. For example, Proxima
Cen b is 20 times closer to its star than we are to the Sun, but it only gets 64% of the light that
Earth gets, because its star is very dim.

## Category: it only talks about size

| Category | Radius | Examples |
|---|---|---|
| Rocky | Up to 1 | Earth (1), TRAPPIST-1 e (0.92) |
| Super-Earth | More than 1 and up to 1.75 | Proxima Cen b (1.02) |
| Sub-Neptune | More than 1.75 and up to 3.5 | K2-18 b (2.37) |
| Sub-Jovian | More than 3.5 and up to 6 | Neptune (3.87) |
| Jovian | More than 6 | Jupiter (10.97), HD 189733 b (12.67) |

**According to whom?** [Kopparapu 2018][k2018]. The limits are not random:

- **1.75:** few planets measure between 1.5 and 2. That gap separates the small ones from the ones
  with more gas, and [Fulton 2017][fulton] found it. 1.75 is right in the middle of it.
- **3.5:** where sub-Neptunes end, also according to Fulton.
- **6:** the largest size that Kopparapu assumes for a planet like Neptune.

What confuses the most:

- **"Rocky" doesn't guarantee that it is made of rock.** The category only sees the size, not what
  the planet is made of.
- **"Super-Earth" is not a better Earth.** It is just bigger. With 1.02 you are already a super-Earth.
- **Neptune is not a "sub-Neptune".** A sub-Neptune is smaller than Neptune.
- **The category doesn't decide whether a planet is habitable.** They are two separate rules. Of the
  29 planets that have the habitable label today, 26 are super-Earths and only 3 are rocky.

## When is a planet potentially habitable?

It has to pass these five questions, in this order. If one fails, it gets no label:

1. **Are we sure it exists?** If any study doubts it, it is out.
2. **Do we have the data?** We need the radius, the starlight and the star's temperature.
3. **Is it the right size?** More than 0.5 and up to 1.6.
4. **Does the model cover its star?** The star can't be hotter than 7200 K.
5. **Does it get the right light?** No more than the maximum and no less than the minimum *for its
   star*.

```mermaid
flowchart TD
    A{Are we sure it exists?} -- Yes --> B{Do we have the data?}
    B -- Yes --> C{Is its radius more than 0.5<br/>and up to 1.6?}
    C -- Yes --> D{Is its star at<br/>7200 K or less?}
    D -- Yes --> E{Is its starlight between the minimum<br/>and the maximum for its star?}
    E -- Yes --> F([Potentially habitable])
    A & B & C & D & E -- No --> G([No label])
```

Each question has its test in [`planet_test.dart`](../../test/planets/models/planet_test.dart),
almost always with a real planet.

### The size: from 0.5 to 1.6

- **Too small (0.5 or less):** it doesn't seem to have enough gravity to keep an atmosphere, according
  to [Kopparapu 2018][k2018], and without an atmosphere there is no liquid water.
- **Too big (more than 1.6):** it is probably not made of rock. [Rogers 2015][rogers] saw that most
  planets of 1.6 are too light to be only rock and iron, so they must have thick layers of gas, water
  or ice.

These two numbers together are the ones that the [Habitable Worlds Catalog][hwc] (HWC), from the
University of Puerto Rico at Arecibo, uses for its list of the most likely planets.

### The light: the limits come from Venus and Mars

With too much light water evaporates, and with too little it freezes. How do we know where the limit
is? By looking at our neighbours:

| Limit | Name in the paper | What happened | The math |
|---|---|---|---|
| Maximum | "Recent Venus" | Venus has had no liquid water for at least 1 billion years. Back then the Sun was 92% as bright as today | 1.92 × 0.92 ≈ 1.77 |
| Minimum | "Early Mars" | Mars had rivers 3.8 billion years ago. The Sun was 75% as bright | 0.43 × 0.75 ≈ 0.32 |

In other words: with 1.77 Venus was already dry, and with 0.32 Mars still had water. The explanation
is in [Kopparapu 2013][k2013], and the numbers we use (1.776 and 0.32) are the corrected version from
[Kopparapu 2014][k2014].

### Why does it change with the star?

Because not all light heats the same. A cold star gives more infrared light, and water vapour absorbs
infrared very well. With the same amount of light, the planet of a red star gets warmer, so it can
take less light before it loses its water:

| Star | Minimum | Maximum |
|---|---|---|
| 3000 K (red dwarf) | 0.21 | 1.48 |
| 4000 K | 0.24 | 1.52 |
| 5780 K (the Sun) | 0.32 | 1.78 |
| 7200 K | 0.39 | 2.08 |

For example, a planet that gets 1.6 passes if its star is like the Sun, but not if it is a red dwarf
of 3000 K. That is exactly one of the cases in `planet_test.dart`.

### The coefficients

`maxStarlightCoefficients` and `minStarlightCoefficients` are the recipe to get those limits for any
star, without having to store a table. They come from table 1 of [Kopparapu 2014][k2014], and they are
used like this:

```
d     = star temperature − 5780
limit = c0 + c1·d + c2·d² + c3·d³ + c4·d⁴
```

- **`d`** is how different the star is from the Sun. If the star is colder, it is negative.
- **The first coefficient (`c0`)** does mean something: it is the limit for the Sun. There `d` is 0 and
  everything else disappears.
- **The other four** mean nothing on their own. They are like the numbers of a `Cubic` in a Flutter
  animation: together they draw the curve. The scientists adjusted them so that the curve goes through
  the results of their climate model.

Example with Proxima Cen b, which has a star of 2900 K and gets 0.64 of light:

```
d       = 2900 − 5780 = −2880
maximum = 1.776 − 0.615 + 0.210 + 0.318 − 0.213 = 1.476
minimum = 0.207   (same math with the other coefficients)
```

0.64 is between 0.207 and 1.476, so it passes. In the code, `_starlightLimit` does this same math
starting from the last coefficient, so that it doesn't have to calculate powers.

### And why don't we use the planet's temperature?

The app shows it, but it doesn't decide anything with it, because it is an estimate that leaves out
the atmosphere. The best example is Venus: without counting its atmosphere it would be at −47 °C, and
it is really at 464 °C. [Kopparapu 2013][k2013] also recommends using the light instead of the
temperature.

## Habitable according to whom?

There isn't a single answer. Some are stricter than others:

| Who | Size it accepts | Light it accepts (star like the Sun) |
|---|---|---|
| **Our app** | Radius from 0.5 to 1.6 | 0.32 to 1.776 |
| HWC, conservative list | Radius from 0.5 to 1.6, or mass from 0.1 to 3 Earths | Same as ours |
| HWC, optimistic list | Radius from 1.6 to 2.5, or mass from 3 to 10 Earths | Same as ours |
| Kopparapu, optimistic zone | Doesn't classify planets, only defines the light | 0.32 to 1.776 |
| Kopparapu, conservative zone | Doesn't classify planets, only defines the light | 0.356 to 1.107 |
| NASA's table | Doesn't say | Doesn't say |

**Careful with the word "conservative", because it doesn't mean the same for both.** In the HWC it is
about size: planets that are probably made of rock. In Kopparapu it is about light: a narrower range,
which comes from the climate model and not from the history of Venus and Mars. We are conservative with
the size and optimistic with the light, just like the conservative list of the HWC.

With NASA's data of January 1, 2027:

- Of 6,488 planets, **29** have our label. With Kopparapu's conservative zone, 18 would be left.
- The conservative list of the HWC (March 2024) also has 29, but they are not the same ones. 26 match.
- **Only in the HWC:** Kepler-186 f, GJ 667 C e and GJ 667 C f. We leave them out because there are
  studies that doubt that they exist.
- **Only in the app:** GJ 3378 b and L 98-59 f, which are not in the HWC's data, and Kepler-438 b. For
  this last one, the HWC calculates a starlight of 1.60 and NASA gives 1.40. The maximum for its star
  is 1.51.

### The same planets according to each one

| Planet | Radius | Starlight | Our app | HWC | Conservative zone |
|---|---|---|---|---|---|
| TRAPPIST-1 e | 0.92 | 0.65 | ✅ | Conservative | ✅ |
| Proxima Cen b | 1.02 | 0.64 | ✅ | Conservative | ✅ |
| Teegarden's Star b | 1.05 | 1.08 | ✅ | Conservative | ❌ Too much light for a red dwarf |
| Kepler-186 f | 1.17 | 0.30 | ❌ It may not exist | Conservative | ✅ |
| LHS 1140 b | 1.73 | 0.43 | ❌ Too big | Optimistic | ✅ |
| K2-18 b | 2.37 | 1.01 | ❌ Too big | Optimistic | ❌ Too much light for a red dwarf |
| TRAPPIST-1 c | 1.10 | 2.21 | ❌ Too much light | Not listed | ❌ |

What if we use the rule with our own solar system?

| Planet | Radius | Starlight | Our rule |
|---|---|---|---|
| Earth | 1 | 1 | ✅ |
| Venus | 0.95 | 1.91 | ❌ Too much light |
| Mars | 0.53 | 0.43 | ✅ |

Yes, **Mars passes**, and it is a desert at −59 °C on average. That is why the label says
"potentially": the rule finds candidates that are worth studying, not planets where you could live.

## What we decided ourselves

No paper says this. These are decisions of the app:

1. **A planet in doubt never gets the label**, even if it meets everything else.
2. **If some data is missing, there is no label.** It doesn't mean that the planet isn't habitable, it
   means that we don't know. Today this happens to 78 planets that do have the right size.
3. **If the star is colder than 2600 K, we don't rule it out: we use the limits of 2600 K**, which is
   as far as the model goes. That way TRAPPIST-1, which is at 2566 K, keeps its four planets with the
   label.
4. **If the star is hotter than 7200 K, there is no label**, because the model doesn't go that far
   either.
5. **We use the optimistic zone**, so that we don't leave out candidates and can compare ourselves with
   the HWC.
6. **The categories have no ends.** Kopparapu only classifies from 0.5 to 14.3. For us, a smaller
   planet is still rocky and a bigger one is still Jovian.

## What the label doesn't know

- **Whether there is an atmosphere, or what it is made of.** It is what matters most, and it isn't in
  the data we use.
- **The real size of some planets.** For 12 of the 29 nobody has measured the radius: NASA estimates it
  from the mass. Proxima Cen b is one of them.
- **The mass.** The HWC accepts planets by their radius or by their mass. We only look at the radius.

## If you change a rule

1. First find who published the new number.
2. Change it in `constants.dart`, with the link to the source.
3. Change the case in `planet_test.dart` that tests that rule.
4. Update this document. The counts (29, 26, 18…) also change when NASA updates its data, which is why
   they have a date.

## Sources

- [Kopparapu 2013][k2013]: where the limits of Venus and Mars come from.
- [Kopparapu 2014][k2014]: the coefficients we use.
- [Kopparapu 2018][k2018]: the categories by size.
- [Fulton 2017][fulton]: the gap between super-Earths and sub-Neptunes.
- [Rogers 2015][rogers]: why planets above 1.6 are probably not made of rock.
- [Habitable Worlds Catalog][hwc]: the conservative and optimistic lists.
- [NASA Exoplanet Archive][nasa]: the data of each planet, and
  [how it calculates the missing values][nasa-calc].
- [NASA's planetary fact sheets][facts]: the data of Venus, Mars, Jupiter and Neptune.

[k2013]: https://arxiv.org/abs/1301.6674
[k2014]: https://arxiv.org/abs/1404.5292
[k2018]: https://arxiv.org/abs/1802.09602
[fulton]: https://arxiv.org/abs/1703.10375
[rogers]: https://arxiv.org/abs/1407.4457
[hwc]: https://phl.upr.edu/hwc
[nasa]: https://exoplanetarchive.ipac.caltech.edu/docs/API_PS_columns.html
[nasa-calc]: https://exoplanetarchive.ipac.caltech.edu/docs/pscp_calc.html
[facts]: https://nssdc.gsfc.nasa.gov/planetary/factsheet/
