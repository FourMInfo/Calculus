# Functions: Questions

My answers to the Questions of the CWJSN chapter [Functions](https://fourm.info/cwjsn/precalc/functions.html). Additional topics were raised as part of these questions, which led to quite a bit of commentary, requiring a split in the chapter 7 document. The rest of the commentary on the chapter itself is on the [07-1 Functions](07-1 Functions.md) page.

## CWJSN functions: Questions

Values marked * were not in my REPL session; they were added afterwards by Claude to complete the comparison. As always, try to answer on your own before looking at the answers.

| Q | Question (CWJSN) | My Julia → result | Answer | Why |
| :--- | :--- | :--- | :--- | :--- |
| 1 | State the domain and range of $f(x) = \lvert x + 2\rvert$ | answered by reasoning, not run | Domain is all real numbers, range is all non-negative numbers | Without the absolute value, the formula is $y = x + 2$, so $x = y - 2$. This reaches every real $x$, including the negative ones: $y = -3$ gives $x = -5$. Negative values of $y$ are excluded by the absolute value, not by the formula: $x = -5$ gives $\lvert -5 + 2\rvert = 3$, not $-3$. So $y$ can never be less than zero. |
| 2 | State the domain and range of $f(x) = 1/(x-2)$ | answered by reasoning, not run | Domain is all real numbers except $2$, range is all real numbers except $0$ | Assigning $x = 2$ gives 1 divided by 0, which is undefined. Hence 2 is excluded from the domain. Every other $x$ is defined by the formula $x = 2 + 1/y$, which is all the rest of the reals. As for the range, since the numerator is fixed at $1$, $y$ can never be $0$. As $x$ gets larger, $y$ gets closer and closer to $0$ but never hits it. As $x$ gets closer to $2$ from above, $y$ grows without limit, and from below it goes to $-\infty$. So $y$ takes every value except $0$. |
| 3 | Which of these functions has a domain of all real $x$, but a range of $x > 0$: $2^x$, $1/x^2$, $\lvert x\rvert$ or $\sqrt{x}$? | answered by reasoning, not run | $f(x) = 2^x$ | $2^x$ is defined for every $x$ and always positive: for a negative $x$ it is a fraction, as in $2^{-10} = 1/1024$. $1/x^2$ has the right range, but isn't defined at 0. $\lvert x\rvert$ has the right domain, but is 0 at 0. $\sqrt{x}$ fails on both: it needs $x \ge 0$, and it is 0 at 0 |
| 4a | From the graph, what is the domain of the `floor` function? | answered by reasoning, not run | The entire real line | every number can be rounded down, integers included: `floor(3)` → `3`\*. On the graph, each bar begins with a filled point, so no $x$ is left out |
| 4b | From the graph, what is the range of the `floor` function? | answered by reasoning, not run | The integers | the bars lie only at whole-number heights, and every integer $k$ is reached, since `floor(k)` is `k`. A number such as 2.5 is never a result. At the moment the chapter's page marks this answer as incorrect and accepts "The entire real line", which is a mistake in the page |
| 5 | Which of these commands will make a function for $f(x) = \sin(x + \pi/3)$: `f = sin(x + pi/3)`, `function f(x) = sin(x + pi/3)`, `f(x)  = sin(x + pi/3)`, `f: x -> sin(x + pi/3)` or `f x = sin(x + pi/3)`? | `f = sin(x + pi/3)` → `ERROR: UndefVarError: x not defined in Main`\*; `function f(x) = sin(x + pi/3)` → `ERROR: ParseError` (unexpected `=`)\*; `f: x -> sin(x + pi/3)` → `ERROR: UndefVarError: f not defined in Main`\*; `f x = sin(x + pi/3)` → `ERROR: ParseError` (extra tokens after end of expression)\* | `f(x)  = sin(x + pi/3)` | The short form consists of the name, the argument in parentheses, `=` and the body. `f = …` calculates a number and needs an `x` that already has a value. `function` goes with a body that closes with `end`, without the `=`; the keyword itself serves as the `begin`. `f: x -> …` is mathematical notation: `Julia` reads the colon as a range that starts at `f` |
| 6 | Which of these commands will create a function for $f(x) = (1 + x^2)^{-1}$: `f(x) = (1 + x^2)^(-1)`, `function f(x) = (1 + x^2)^(-1)`, `f(x) := (1 + x^2)^(-1)`, `f[x] =  (1 + x^2)^(-1)` or `def f(x): (1 + x^2)^(-1)`? | `f(x) := (1 + x^2)^(-1)` → `ERROR: syntax: unsupported assignment operator ":="`\*; `f[x] = (1 + x^2)^(-1)` → `ERROR: UndefVarError: x not defined in Main`\*; `def f(x): (1 + x^2)^(-1)` → `ERROR: ParseError` (extra tokens after end of expression)\* | `f(x) = (1 + x^2)^(-1)` | Same as in Q5. Square brackets are for the entries of a container, so `f[x] = …` tries to change entry `x` of `f`. `def` is how `Python` defines a function |
| 7 | Will `phone_plan(x) = x < 500 ? 30.0 : 30 + 0.10 * (x-500)` create a function that is $30$ for $x < 500$ and $30 + 0.10 \cdot (x-500)$ otherwise? | `phone_plan(50)`, `phone_plan(499)` and `phone_plan(500)` → `30.0`; `phone_plan(501)` → `30.1`; `phone_plan(505)` → `30.5`; with parentheses added, `phone_plan(x) = x < 500 ? 30.0 : (30 + 0.10) * (x-500)`: `phone_plan(500)` → `0.0` | Yes | `*` binds more tightly than `+`, so the last part means `30 + (0.10 * (x-500))`, as in the formula. My second version shows what the function is _not_ doing: there the whole `30.1` is multiplied by `x-500`, which is 0 at 500. The two versions agree at 501, where `x-500` is 1, so it takes 505 to tell them apart: the second version would give 150.5 |
| 8 | `max(0, x)` is `0` if `x` is negative, but otherwise takes the value of `x`. Is `a_max(x) = x < 0 ? x : 0.0` the same? | the corrected version, `a_max(x) = x < 0 ? 0.0 : x`: `a_max(10)` → `10`, `a_max(-10)` → `0.0`; the chapter's version: `a_max(10)` → `0.0`\*, `a_max(-10)` → `-10`\* | No | The chapter's version has the two results the wrong way round: it keeps the negative numbers and turns the positive ones into 0 |
| 9a | Does `a_normal(x; mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)` implement the normal distribution, with the default values $\mu = 0$ and $\sigma = 1$? | answered by reasoning, not run | Yes | The body is the chapter's formula written in `Julia`, and the defaults are after the semicolon. In this formula $\sigma$ stands where the variance usually does, so it is not the standard deviation |
| 9b | What value of $\mu$ is used if the function is called as `f(x, sigma=2.7)`, as `f(x, mu=70)` and as `f(x, mu=70, sigma=2.7)`? | answered by reasoning, not run | 0, 70 and 70 | Read it off the call: if `mu` is given, that value is used, and if not, use the default. Keyword arguments are matched by name, so their order doesn't matter: `a_normal(1, sigma=2.7, mu=70) == a_normal(1, mu=70, sigma=2.7)` → `true`\*. The chapter writes `f`, the name in the formula, but to run the calls you need the name in the code, `a_normal` |
| 10a | With a comma in place of the semicolon, `C(x, mu=0, sigma=1) = …`, what value of `mu` is used by `C(1, 70, 2.7)`, by `C(1, 70)` and by `C(1)`? | `C(x, mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)` → `C (generic function with 3 methods)`; the calls answered by reasoning, not run | 70, 70 and 0 | these are positional arguments, so `mu` is always the second one. See [How many methods default values create](@ref "How many methods default values create") below |
| 10b | Will the call `C(1, mu=70)` use a value of `70` for `mu`? | `C(1, mu=70)` → `ERROR: MethodError: no method matching C(::Int64; mu::Int64)`, `This method does not support all of the given keyword arguments (and may not support any).` | No, there will be an error that the function does not accept keyword arguments | the name of a positional argument can't be used in the call. To set `mu`, write `C(1, 70)` |
| 11 | `klamp(x, a, b) = x < a ? a : (x > b ? b : x)` mirrors the built-in `clamp`. Can you tell what it does? | `klamp(5, 1, 5)` → `5`; `klamp(3, 1, 5)` → `3`\*; `klamp(5, 6, 10)` → `6`; `klamp(5, 0, 4)` → `4` | If `x` is in `[a,b]` it returns `x`, otherwise it returns `a` when `x` is less than `a` and `b` when `x` is greater than `b` | the results `6` and `4` rule out the choice with `NaN`. They also rule out `max(min(x,a),b)`, which gives `10`\* for `klamp(5, 6, 10)`: it has `a` and `b` the wrong way round, and `max(min(x,b),a)` would be right. See also [Is Verzani's `clamp` pipe one function or two?](@ref "Is Verzani's `clamp` pipe one function or two?") |
| 12 | What happens if you forget the extra parentheses in `(sin ∘ cos)(pi/4)` and call `sin ∘ cos(pi/4)`? | `(sin ∘ cos)(pi/4)` → `0.6496369390800625`; `sin ∘ cos(pi/4)` → `sin ∘ 0.7071067811865476`; `(sin ∘ cos(pi/4))(1)` → `ERROR: MethodError: objects of type Float64 are not callable.` | You get a `generic` function, but this won't be callable. If tried, it will give a method error | `cos(pi/4)` is calculated first, and `∘` then joins `sin` to that number without checking that it is a function. So creating the composition works, and only calling it fails. At the moment the chapter's page accepts "You get a `MethodError`" instead, but as you see, the line itself gives no error. The chapter's note then uses `sc = sin ∘ cos`: see [Reusing the name of a function](@ref "Reusing the name of a function") below |
| 13 | What is the value of `1 \|> sin \|> cos`? | `1 \|> sin \|> cos` → `0.6663667453928805`; `cos(sin(1))` → `0.6663667453928805`\*; `sin(cos(1))` → `0.5143952585235492` | It is `0.6663667453928805`, the same as `cos(sin(1))` | a pipe works from left to right, so `sin` is applied first. In a composition the function on the right is applied first, so the same calculation is `(cos ∘ sin)(1)` |
| 14 | What is output by `fn = !iseven` followed by `fn(3)`? | `fn = !iseven` → `!iseven`; `fn(3)` → `true`; as a named function, `fn(x) = !iseven(x)`: `fn(3)` → `true` | `true` | 3 is not even. Both versions give the same result, because both call `iseven` first and then reverse its result with `!`. The difference is in how `fn` is made: `fn = !iseven` assigns a function to a variable. Here `!` is applied to the function `iseven` and returns a new function. `fn(x) = !iseven(x)` is a function definition. Here `!` is applied to the result of `iseven(x)`. The first is useful when you pass it on to another function, because you don't have to define one first: `filter(!iseven, 1:6)` → `[1, 3, 5]`\* |
| 15a | Repeat the secant method two more times to find a better approximation for $\sqrt{2}$. What is the value of `c` found? | `c = secant_intersection(f, a, b)` → `4//3`; `d = secant_intersection(f, c, b)` → `7//5`; `e = secant_intersection(f, c, d)` → `58//41`; using 2 again, `secant_intersection(f, d, b)` → `24//17` | `58//41` | each step uses the last two points, not the first ones again: see [Which two points the secant method uses](@ref "Which two points the secant method uses") below |
| 15b | How small is the value of $f(c)$ for this value? | `f(e)` → `2//1681`; `float(f(e))` → `0.001189767995240928` | 0.00119 | the fraction shows more than the decimal: $58^2 = 3364$ is just 2 more than $2 \cdot 41^2 = 3362$, and $41^2 = 1681$ |
| 15c | How close is this answer to the true value of $\sqrt{2}$? | `e - sqrt(2)` → `0.00042058396836819334` | about 4 parts in 10,000 | you can read it off: the 4 is in the fourth decimal place. "This answer" means `c` (my `e`), not $f(c)$ from the question before. The other choices are the distances at other steps: 8 parts in 100 for `4//3`, 1 part in 100 for `7//5`, and 2 parts in 1,000,000 for `816//577`, one step further |
| 16 | Which of these solutions is **not** helpful if `h` and `g` are already defined: `f = h - g`, `f(x) = h(x) - g(x)` or `x -> h(x) - g(x)`? | with `h(x) = 3-x` and `g(x) = x^2`: `z = x -> h(x) - g(x)`: `z(3)` → `-9`; `f(x) = h(x) - g(x)`: `f(3)` → `-9`; `q = h - g` → `ERROR: MethodError: no method matching -(::typeof(h), ::typeof(g))` | Just use `f = h - g` | `-` has methods for numbers, but none for two functions. In the other two, `h(x)` and `g(x)` are calculated first, so `-` gets two numbers. `!iseven` in Q14 does work, because `!` has a method for a function. For what the difference is used for, see [Solving `h(x) = g(x)` with the difference](@ref solving-h-equals-g) below |
| 17a | With a telescope, stars of magnitude 10 can be seen. How many stars are visible in the sky with such a telescope? | `N(6) * total_square_degrees` → `5047.253627524539`; `n_10 = N(10)` → `8.128305161640986`; `n_10 * total_square_degrees` → `335316.6578566303` | about 335,317 | $N(m)$ is the number of stars in one square degree, so you multiply by the number of square degrees in the whole sky: see [What is a square degree?](@ref what-is-a-square-degree) below. That is about 66 times as many stars as the 5047 you can see without a telescope |
| 17b | A photograph of a star cluster covers 5 square degrees. The cluster contains stars of magnitude between 11 and 15, and the photograph shows 5237 stars. What did the astronomer estimate? | `n_11 = N(11)` → `21.607275033932893`; `n_15 = N(15)` → `716.143410212902`; `expected = (n_15 - n_11) * 5` → `3472.680675894846`; `5237 - expected` → `1764.319324105154` | about 1764 | $N(15)$ also counts the stars brighter than magnitude 11, so you subtract $N(11)$. The question itself makes little sense: see [What is wrong with the star cluster question?](@ref "What is wrong with the star cluster question?") below |
| 17c | If a star of magnitude 5 difference is 100 times brighter, what is the scale of the logarithm? | answered by reasoning, not run | $\sqrt[5]{100}$ | $\log_a(100x) - \log_a(x) = \log_a(100x/x) = \log_a(100)$, because subtracting logarithms means dividing the numbers inside. So $\log_a(100) = 5$, which means $a^5 = 100$. `100^(1/5)` → `2.51188643150958`\*: each step of one magnitude is about 2.5 times in brightness. The other choices are too big: `5^5` → `3125`\*, and $\sqrt{100} = 10$ gives `10^5` → `100000`\* |
| 18a | The range of $f(x) = x^2 + 2$ can easily be identified. Does the bound computed with `IntervalArithmetic` match exactly? | `ab = IntervalArithmetic.interval(-Inf, Inf)` → `(-∞, ∞)_dac`; `u(x) = x^2 + 2`; `u(ab)` → `[2.0, ∞)_dac_NG` | Yes | $x^2$ is never negative and reaches every number from 0 up, so the range is $[2, \infty)$. For the letters after the interval, see [What do the letters after an interval mean?](@ref "What do the letters after an interval mean?") below |
| 18b | Does `sin(0..pi)` **exactly** match the interval of $[0,1]$? | `ab = IntervalArithmetic.interval(0, pi)` → `[0.0, 3.1416]_com`; `sin(ab)` → `[-3.21625e-16, 1.0]_com`; as the chapter writes it, `sin(0..pi)` → `ERROR: MethodError: no method matching sin(::ClosedInterval{Float64})`\* | No | the lower end is a tiny bit below 0. The chapter's own line doesn't run, because `0..pi` makes a set and not an interval of the package `IntervalArithmetic`, as the chapter itself explains |
| 18c | Guess why or why not? | `sin(3.1415926535897936)` → `-3.216245299353273e-16`\* | It does not. The bound found is a provably known bound. The small deviation is due to the possible errors in evaluation of the `sin` function near the floating point approximation of `pi` | the other choice says that it does match, so 18b rules it out. But the deviation comes from $\pi$ and not from `sin`: see [Why does the interval for `sin` start below 0?](@ref why-does-the-interval-for-sin-start-below-0) below |
| 18d | Make a graph of $f(x) = x^x$. Does the interval found above provide a nearly exact estimate of the true range? | `f(x) = x^x`; `I = IntervalArithmetic.interval(0, Inf)` → `[0.0, ∞)_dac`; `f(I)` → `[0.0, ∞)_trv`; `plot(f, 0, 2)`\* | No | on the graph the curve doesn't come near 0: its lowest point is about 0.69. The end of the graph has to be small, since with 10 you see nothing of this: $10^{10}$ is ten billion |
| 18e | Any thoughts on why? | chosen by elimination, not run | The guarantee of `IntervalArithmetic` is a _bound_ on the interval, not the _exact_ interval. In the case where the variable `x` appears more than once, it is treated formulaically as an _independent_ quantity … This is the "dependence problem" in interval arithmetic | the other choice says that the interval is nearly exact, so 18d rules it out. For what the answer means, see [What is the dependence problem?](@ref "What is the dependence problem?") below |

### How many methods default values create

The chapter says that `B(w, h=5) = w * h` "Actually creates two functions". In `Julia`'s terms it is one function with two methods, and that is the count only for this case of one default value. Actually, the rule is one method for each default value, plus one for the call that gives every possible argument:

```julia
B(w, h=5) = w * h              # B (generic function with 2 methods)
C(x, mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)
                               # C (generic function with 3 methods)
```

The three methods of `C` are `C(x)`, `C(x, mu)` and `C(x, mu, sigma)`. The shorter ones pass the call on with the defaults filled in: `C(x)` calls `C(x, 0, 1)`, and `C(x, mu)` calls `C(x, mu, 1)`.

In both examples the number of methods is also the number of arguments, but only because each has just one argument without a default. With two of them, `w` and `l`, the count is different:

```julia
V(w, l, h=5) = w * l * h       # V (generic function with 2 methods)
V(2, 3)                        # 30
V(2, 3, 4)                     # 24
```

`V` has three arguments but only two methods, `V(w, l)` and `V(w, l, h)`. `w` and `l` always have to be given, so together they add just one method, not two. `V(2)` gives a `MethodError`.

There is no method for "`sigma` but not `mu`", because arguments can be left out only from the right. To set `sigma` you have to give `mu` as well, even when you want its default:

```julia
C(1, 0, 2.7)                   # 0.20174523208589615
```

If you use a semicolon instead of a comma, as in `a_normal`, the function has only one method, and you set the other arguments by name, not position:

```julia
a_normal(x; mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)
                               # a_normal (generic function with 1 method)
a_normal(2, 1, 2)              # ERROR: MethodError: no method matching a_normal(::Int64, ::Int64, ::Int64)
a_normal(2, mu=1)              # 0.24197072451914337
```

### Reusing the name of a function

In a note, the chapter says that you can "define a function `sc = sin ∘ cos`" and then call `sc(pi/4)`. That works, but `sc` is a variable whose value is a function, not a named function (see [Generic and anonymous functions](@ref "Generic and anonymous functions")). The difference becomes apparent when you use the name again. First the variable:

```julia
sc = sin ∘ cos
sc(pi/4)                       # 0.6496369390800625
sc = 10                        # accepted without a warning
sc(pi/4)                       # ERROR: MethodError: objects of type Int64 are not callable.
sc(x) = (sin ∘ cos)(x)         # ERROR: cannot define function sc; it already has a value
```

The composed function is gone, but the name stays behind like a bone in your throat: `sc` is a variable now, and until you restart `Julia` you can't use it for a named function. This is one reason I don't like the variable option. Please note, however, that if I first assign the function to another variable I can still access it:

```julia
sc = sin ∘ cos
other = sc                     # sin ∘ cos
sc(pi/4)                       # 0.6496369390800625
sc = 10
sc(pi/4)                       # ERROR: MethodError: objects of type Int64 are not callable.
other(pi/4)                    # 0.6496369390800625
```

Now a named function:

```julia
sin_cos(x) = (sin ∘ cos)(x)
sin_cos = 10                   # ERROR: invalid assignment to constant Main.sin_cos. This redefinition may be permitted using the `const` keyword.
sin_cos(pi/4)                  # 0.6496369390800625
```

The function name is protected, and it still works. Only the error message is disconcerting, because nobody wrote `const`. We'll discuss that in the next section.

#### What does `const` do to the function?

When you define a named function, `Julia` makes its name a constant. That is why, unlike a variable, it can't accidentally be assigned to something else. However, there still is a way to reuse the name on purpose if you really want to, and that is what the hint about `const` is talking about. Using `const` will make the name refer to something else:

```julia
sin_cos(x) = (sin ∘ cos)(x)
user(x) = sin_cos(x) + 1       # a function that uses sin_cos

const sin_cos = pi/4           # 0.7853981633974483: the name now belongs to a number
sin_cos(pi/4)                  # ERROR: MethodError: objects of type Float64 are not callable.
```

Here too, using another name will give us access to the original function, even if we overwrite the name with `const`:

```julia
sin_cos(x) = (sin ∘ cos)(x)
other = sin_cos                # a second name for the same function
user(x) = sin_cos(x) + 1       # a function that uses sin_cos

const sin_cos = pi/4           # 0.7853981633974483: the name now belongs to a number
sin_cos(pi/4)                  # ERROR: MethodError: objects of type Float64 are not callable.
other(pi/4)                    # 0.6496369390800625: the function still works
other                          # sin_cos (generic function with 1 method)
user(pi/4)                     # ERROR: MethodError: objects of type Float64 are not callable.
```

The function still calls itself `sin_cos`, although that name now belongs to a number. `user` no longer works, because it looks up `sin_cos` by name and finds the number. Without the second name there would be no way left to call the function. With it, you can undo the change:

```julia
const sin_cos = other
sin_cos(pi/4)                  # 0.6496369390800625
user(pi/4)                     # 1.6496369390800625
```

#### Why does `const` work when `=` doesn't?

It looks like a strange loophole: `sin_cos = other` gives the same "invalid assignment to constant" error as before, but `const sin_cos = other` is accepted. The two ask for different things:

- An assignment, `sin_cos = other`, puts another value under the name. A constant is a promise that this won't happen, and `Julia` relies on that promise when it compiles functions such as `user`. So it refuses.
- A new declaration, `const sin_cos = other`, says that from now on the name is this constant instead. `Julia` then knows that whatever was compiled with the old one is out of date, and compiles it again when it is next used.

So it is less a loophole than a safety catch: you can replace a constant, but you have to say that you mean it. The [manual](https://docs.julialang.org/en/v1/manual/variables-and-scoping/#Constants) says that replacing a constant without `const` is not allowed, and that:

> All other definitions of constants are permitted, but may cause significant re-compilation

This is new in `Julia` 1.12. Before that, a constant could only be redefined with a value of the same type, so a function could not become a number. It is useful in the REPL or in a notebook, where you try things out and change your mind. In a program there is rarely a reason to do it.

#### A failed assignment also takes the name

I ran into this when I tried the difference of two functions in Q16, and then wanted to use `q` for the function in the question about counting stars:

```julia
h(x) = 3 - x
g(x) = x^2
q = h - g                      # ERROR: MethodError: no method matching -(::typeof(h), ::typeof(g))
q                              # ERROR: UndefVarError: `q` not defined in `Main`
q(m) = 2m                      # ERROR: cannot define function q; it already has a value
```

The two last messages seem to contradict each other: `q` is not defined, but it already has a value. The second one is misleading. The assignment failed, so `q` never got a value, but `Julia` had already reserved the name for a variable. That is enough to prevent you from using it for a named function.

This time `const` doesn't help either:

```julia
const q = 1                    # ERROR: cannot declare Main.q constant; it was already declared global
```

With `sin_cos` you replaced one constant with another. `q` is a variable, and a variable can't be turned into a constant afterwards. You can still assign to it, so `q = m -> 2m` works, but then `q` is a variable whose value is a function. For a named function, use another name or restart `Julia`.

### Which two points the secant method uses

The chapter gives the first step and asks you to repeat the method two more times, but doesn't say which points to use. Each step uses the last two, so the starting points drop out one after the other:

| Step | Points used | Result |
| :--- | :--- | :--- |
| 1 | 1 and 2 | `4//3` |
| 2 | 2 and `4//3` | `7//5` |
| 3 | `4//3` and `7//5` | `58//41` |

```julia
secant_intersection(f, a, b) = b - f(b) * (b - a) / (f(b) - f(a))
f(x) = x^2 - 2

a, b = 1//1, 2//1
c = secant_intersection(f, a, b)    # 4//3
d = secant_intersection(f, b, c)    # 7//5
e = secant_intersection(f, c, d)    # 58//41
```

The order of the two points makes no difference, because the line through them is the same: `secant_intersection(f, c, b)` also gives `7//5`.

On my first try at step 3 I used 2 again instead of `4//3`:

```julia
secant_intersection(f, d, b)        # 24//17
```

This is not a wrong calculation, and it also approaches $\sqrt{2}$, only more slowly: `24//17` is about 0.0024 too small, while `58//41` is about 0.0004 too large. Keeping the old point is what a related method, called _false position_, does here. It always keeps two points with the root between them. Both `4//3` and `7//5` are smaller than $\sqrt{2}$, so it would have to keep 2. The secant method doesn't check where the root is and always takes the two newest points.

### [Solving `h(x) = g(x)` with the difference](@id solving-h-equals-g)

The chapter introduces the difference of functions with this sentence:

> The tools available solve $f(x)=0$, but problems may present as solving for $h(x) = g(x)$ or even $h(x) = c$, for some constant.

I misunderstood this at first. I thought it meant that the difference might be a problem when `h` and `g` are the same function, so I tried it with $x^2$ for both. The result was 0, and I couldn't see what the problem was. But the sentence is about finding where two _different_ functions have the same value, which is where their graphs cross.

The tools, such as `find_zero`, can only look for an $x$ where one function is 0. So you have to turn the question about two functions into a question about one. If $h(x) = g(x)$, then $h(x) - g(x) = 0$, and the other way round. So the zeros of the difference are the solutions:

```julia
using Calculus                       # for find_zero and find_zeros
h(x) = 3 - x
g(x) = x^2
f(x) = h(x) - g(x)

f(3)                                 # -9: not a solution, h is 9 below g
f(1)                                 # 1: h is above g
f(2)                                 # -3: h is below g
```

Between 1 and 2 the difference changes from positive to negative, so the graphs cross somewhere in between:

```julia
c = find_zero(f, (1, 2))             # 1.3027756377319946
h(c)                                 # 1.6972243622680054
g(c)                                 # 1.6972243622680052
```

At `c` the two functions have the same value, apart from rounding in the last digit. It is not the only solution, since the line crosses the parabola twice:

```julia
find_zeros(f, -5, 5)                 # [-2.3027756377319943, 1.3027756377319946]
```

If you need the difference only once, you don't have to give it a name:

```julia
find_zero(x -> h(x) - g(x), (1, 2))  # 1.3027756377319946
```

For $h(x) = c$, you subtract the constant. For example, $x^2 = 2$:

```julia
find_zero(x -> g(x) - 2, (1, 2))     # 1.4142135623730951
```

`g - 2` gives a `MethodError`, just like `h - g`: `-` has no method for a function and a number either.

My first example was the special case where the question has no interesting answer: if `h` and `g` are the same function, every $x$ is a solution.

### [What is a square degree?](@id what-is-a-square-degree)

The question about counting stars says:

> A square degree is a unit of a solid angle. An entire sphere has a solid angle of $4\pi$ and $4\pi \cdot (180/\pi)^2$ square degrees.

This gives the size of the whole sphere twice, in two different units, but leaves out the name of the first one. It should say that the sphere has a solid angle of $4\pi$ _steradians_, which is $4\pi \cdot (180/\pi)^2$ square degrees.

An ordinary angle measures how wide something looks from where you stand. A solid angle measures how much of your whole view it covers, so it is the same idea for an area instead of a width. For stars, it is the size of a patch of sky.

| | Ordinary angle | Solid angle |
| :--- | :--- | :--- |
| Natural unit | radian: arc length on a circle of radius 1 | steradian: area on a sphere of radius 1 |
| Everything | full circle: $2\pi$ radians | full sphere: $4\pi$ steradians |
| Everyday unit | degree | square degree: a tiny patch 1° wide and 1° high |

The $4\pi$ comes from the surface area of a sphere, $4\pi r^2$, with $r = 1$.

The $(180/\pi)^2$ converts steradians to square degrees. One radian is $180/\pi$ degrees, about 57.3. A small patch has a width and a height, and both have to be converted, so the factor is used twice. It is the same with any area: 1 m is 100 cm, but 1 m² is $100^2 = 10000$ cm².

```julia
180/pi                               # 57.29577951308232: degrees in one radian
(180/pi)^2                           # 3282.806350011744: square degrees in one steradian
4pi * (180/pi)^2                     # 41252.96124941928: square degrees in the whole sphere
```

For comparison, the full moon is about half a degree wide and covers only about 0.2 square degrees.

The question needs this because $N(m)$ is the number of stars in _one_ square degree. For the whole sky you multiply it by the number of square degrees in the sky, `total_square_degrees`. For the star cluster you multiply by 5 instead, because the photograph covers 5 square degrees.

The whole sphere includes the half of the sky that is below your horizon, so from one place you can see only about half of that number at a time.

### What is wrong with the star cluster question?

The second part of the question about counting stars says:

> A photograph is taken of a faint star cluster covering 5 square-degrees of space. The cluster contains stars of magnitude between $11.0$ and $15.0$. The stars seen in the photograph number $5237$. The astronomer estimates there are $5237$ _minus_ the expected number of stars in this cluster. What did she estimate?

I got the answer the chapter accepts mechanically, just by following the wording:

```julia
q(m) = -0.0003*m^3 + 0.0019*m^2 + 0.484*m - 3.82
N(m) = 10.0^(q(m))
expected = (N(15) - N(11)) * 5       # 3472.680675894846
5237 - expected                      # 1764.319324105154
```

But it made no sense to me. If she photographed the cluster, how can there be more stars in the photograph than in the cluster? And how does she know that the stars in the cluster have magnitudes between 11 and 15, before she has measured anything else? It would take many more measurements to find that out, and it is hard to believe that a cluster has stars of exactly those magnitudes and no others. As a description of what an astronomer does, the question is totally artificial and almost nonsensical.

#### Why are there more stars than the cluster's?

This part does have an explanation, although the question doesn't give it. A photograph shows everything in that direction, whatever its distance. So the 5237 stars are of two kinds: those that belong to the cluster, and ordinary stars that happen to lie in the same patch of sky, in front of the cluster or behind it.

You can't tell them apart just by looking at the photograph. But the formula says how many ordinary stars to expect in a patch of that size, about 3473. The other 1764 or so are put down to the cluster. This is an estimate of how many stars belong to the cluster, not of which ones.

So "the expected number of stars in this cluster" is the wrong way round: the expected number is that of the ordinary stars, and what is left over is the cluster. This phrase is what held me up: if you take it literally, you subtract the cluster's own stars from the photograph, and the result can't be the number of stars in the cluster.

#### What she can't know

A magnitude here is how bright a star looks from Earth, not how bright it really is. So she can measure it for every star in the photograph, without knowing the star's distance or whether it belongs to the cluster.

What she can't get from the photograph is which magnitudes the _cluster's_ stars have. For that she first has to know which stars belong to it, and that is just what she is trying to find out. A real cluster also doesn't stop at magnitude 15. It normally has many fainter stars, which the photograph may simply not show.

The question also leaves out these assumptions:

- **The 5237 counts only stars between magnitudes 11 and 15.** The question says "the stars seen in the photograph", but brighter stars would show up too. If they were counted, you would have to subtract `5 * N(15)`, and the estimate would be about 1656.
- **This patch of sky is average.** This is the biggest assumption. $N(m)$ is an average, but there are far more stars towards the Milky Way than away from it.
- **The expected number is exact.** Even in an average patch the number varies by chance, by roughly $\sqrt{3473}$, which is about 59. So "about 1800" is a more honest answer than 1764.

#### How would it work in the real world?

1. She chooses a range of magnitudes that the photograph shows reliably, and counts all the stars in that range. Now 11 to 15 is her choice of what to count, not a fact about the cluster.
2. She counts the stars in the same range in a patch of the same size next to the cluster. This is better than an average for the whole sky, because the number of ordinary stars there is likely to be similar.
3. The difference is an estimate of how many stars _in that range_ belong to the cluster. It says nothing about the brighter or fainter ones.
4. To find out which stars belong to the cluster, she needs other measurements: their distances and their motions. The stars of a cluster are at about the same distance and move together, while the ordinary stars don't.

#### Wordings that make more sense

The question is there to practise `N(15) - N(11)`: since $N(m)$ counts all the stars _brighter_ than $m$, you have to subtract to get the number between two magnitudes. These versions would do that without the puzzle:

- **With the same numbers and the same answer:** "A photograph covers 5 square degrees of sky, including a faint star cluster. The astronomer counts 5237 stars in it with magnitudes between 11.0 and 15.0. Some of them belong to the cluster, and the others just lie in the same direction. If the number of other stars is average for the sky, how many of the stars she counted belong to the cluster?"
- **Without a cluster:** "A photograph covers 5 square degrees of an average part of the sky. How many stars with magnitudes between 11.0 and 15.0 do you expect to see in it?" The answer is `expected`, about 3473.
- **As a test of the formula:** "An astronomer counts 5237 stars with magnitudes between 11.0 and 15.0 in 5 square degrees of sky. How many more is that than the formula predicts, and what could explain the difference?" Here the cluster is one possible explanation, and the Milky Way is another.

### [Why does the interval for `sin` start below 0?](@id why-does-the-interval-for-sin-start-below-0)

In the last question you can see by inspection _that_ the interval doesn't match, both for `sin` and for $x^x$. But there is no way to know _why_ from what the chapter has said up to that point. All you can do is pick the choice that sounds like an explanation. It would have been better to simply explain it, so here are the explanations.

```julia
import IntervalArithmetic
ab = IntervalArithmetic.interval(0, pi)            # [0.0, 3.1416]_com
sin(ab)                                            # [-3.21625e-16, 1.0]_com
```

The lower end should be 0, so it looks as if the problem is at $x = 0$. But `sin(0)` is exactly 0. The problem is at the other end, at $\pi$:

```julia
sin(IntervalArithmetic.interval(0, 3))             # [0.0, 1.0]_com: has 0, stops before pi
sin(IntervalArithmetic.interval(1, pi))            # [-3.21625e-16, 1.0]_com: has pi, but not 0
```

$\pi$ can't be stored exactly as a floating point number. The package promises that the real $\pi$ is inside the interval, so it takes the next number _above_ $\pi$ as the end. There the sine is already negative:

```julia
IntervalArithmetic.sup(ab)                         # 3.1415926535897936: the upper end, about 3.2e-16 more than pi
sin(3.1415926535897936)                            # -3.216245299353273e-16
```

So `sin` is calculated correctly, for an interval that is a tiny bit longer than $[0, \pi]$.

### What is the dependence problem?

The chapter's answer uses two terms that it doesn't explain: "independent quantity" and "dependence problem". They are easiest to see in a simpler example. If $x$ is a number in $[0, 1]$, then $x - x$ is always 0. But the package gives something else:

```julia
import IntervalArithmetic
J = IntervalArithmetic.interval(0, 1)
J - J                                              # [-1.0, 1.0]_com
```

It only sees "a number in $[0, 1]$ minus a number in $[0, 1]$", and doesn't know that both are the _same_ number. So it allows $0 - 1 = -1$ and $1 - 0 = 1$. This is what it means to treat each $x$ as an _independent_ quantity. In reality the second $x$ _depends_ on the first, and ignoring that makes the interval too wide. That is the _dependence problem_.

The same happens with $x^x$, where $x$ also appears twice. The package calculates $x^y$, with any $x$ and any $y$ in the interval:

```julia
f(x) = x^x
f(IntervalArithmetic.interval(0, Inf))             # [0.0, ∞)_trv
```

That includes $0^{0.5} = 0$, so the lower end is 0. In the real $x^x$ the two numbers are always equal, and the lowest value is at $x = 1/e$:

```julia
f(1/exp(1))                                        # 0.6922006275553464
```

The interval is still correct as a _bound_: every value of $x^x$ is inside it. It is just wider than the range. In $x^2 + 2$ the $x$ appears only once, so there is nothing to ignore, and the interval is exact.

### What do the letters after an interval mean?

`IntervalArithmetic` prints letters after each interval, such as `[0.0, 3.1416]_com`. The chapter doesn't explain them. They are called _decorations_, and they tell you how well the calculation went:

| Decoration | Name | Meaning | Example |
| :--- | :--- | :--- | :--- |
| `com` | common | the function is defined, continuous and bounded on the interval: the best result | `sin(interval(0, pi))` |
| `dac` | defined and continuous | the same, but something infinite was involved | `interval(0, Inf)` |
| `def` | defined | defined, but not continuous | `floor(interval(0.5, 1.5))` |
| `trv` | trivial | no promise: the function may not be defined on the whole interval | `sqrt(interval(-1, 4))` |
| `ill` | ill-formed | not an interval at all; it is printed as `NaI`, "not an interval" | `interval(2, 1)` |

The result for $x^x$ has `trv` because of 0. The decoration is better if you leave 0 out:

```julia
import IntervalArithmetic
f(x) = x^x
f(IntervalArithmetic.interval(0, 2))               # [0.0, 4.00001]_trv
f(IntervalArithmetic.interval(1, 2))               # [1.0, 4.00001]_com
```

`_NG` is something else, and stands for "not guaranteed". It appears when you mix an ordinary number into the calculation, such as the `2` that is added in $x^2 + 2$. The package can't know whether that number is exact: a `0.1`, for example, already has a rounding error. If you make the number an interval too, the `_NG` disappears:

```julia
ab = IntervalArithmetic.interval(-Inf, Inf)
ab^2 + 2                                           # [2.0, ∞)_dac_NG
ab^2 + IntervalArithmetic.interval(2)              # [2.0, ∞)_dac
```
