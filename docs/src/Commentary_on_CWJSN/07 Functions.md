# Functions

Commentary on the CWJSN chapter [Functions](https://fourm.info/cwjsn/precalc/functions.html).

## Cases and the ternary operator

Below are some details about various case expressions created by Claude and edited by me. The results are from Julia 1.13.5.

### More than two cases

Verzani notes that a function that has only two cases can be expressed using a ternary operator. A ternary has only two cases. So how do you express a third "otherwise" case if you need it? He gives as an example a sign function $s(x)$ and he implements it (using a sort of "forced" third case) with a ternary operator nested inside a second one:

```julia
s(x) = x < 0 ? -1 :
    x > 0 ? 1 : error("0 is not in the domain")
```

A second nested ternary looks awkward as Verzani showed it. Are there alternative approaches for expressing a final `else`? There are, in fact, three possible options:

1. `Julia` offers an `if` written as an expression.
2. A second ternary need not look nested: laid out as a table, a chain of ternaries reads like the cases in the mathematics.
3. There is a `Julia` package, `Match.jl`, that adds pattern matching.

One function that looks like an alternative, `ifelse`, is not actually one.

We show all these options (and the non-option) in the examples below. The examples are all implementations of `Julia`'s own `sign` for integers, which does actually have three cases since it gives $0$ at $0$:

$$\operatorname{sign}(x) = \begin{cases} -1 & x < 0 \\ \phantom{-}0 & x = 0 \\ \phantom{-}1 & x > 0 \end{cases}$$

#### `if` … `elseif` … `else` is an expression

In `Julia` an `if` block is an expression: it returns the value of the branch that is taken. So it can be the right-hand side of a one-line definition:

```julia
f(x) = if x < 0; -1; elseif x == 0; 0; else 1; end
f.([-2, 0, 3])    # [-1, 0, 1]
```

The semicolons separate the parts on one line. Without them `x < 0 -1` would be read as `x < 0 - 1`. Written over several lines, as Verzani writes his `if` block, the same definition needs no semicolons.

#### A chain of ternaries is a case table

The ternary operator groups from the right: `a ? b : c ? d : e` is read as `a ? b : (c ? d : e)`.

This grouping can be checked with `Meta.parse`. It takes a string of `Julia` code and returns the expression the parser builds from it, without running it. So it shows how `Julia` groups a line before anything is evaluated, and the names in it need no values:

```julia
Meta.parse("a ? b : c ? d : e")
# :(if a
#       b
#   else
#       if c
#           d
#       else
#           e
#       end
#   end)
```

The ternary chain is an `if a` whose `else` holds an `if c`. So a chain needs no parentheses, and with one condition per line it reads like the brace above:

```julia
t(x) = x < 0  ? -1 :
       x == 0 ?  0 :
                 1
t.([-2, 0, 3])    # [-1, 0, 1]
```

Verzani's `s(x)` is a chain of the same shape, with `x > 0` as its second condition and `error("0 is not in the domain")` as its last line.

#### `ifelse` is not an alternative

`Base` has a function `ifelse(c, a, b)`, which returns `a` when `c` is `true` and `b` otherwise. It takes only two branches, so three cases need one `ifelse` inside another:

```julia
u(x) = ifelse(x < 0, -1, ifelse(x == 0, 0, 1))
u.([-2, 0, 3])    # [-1, 0, 1]
```

This works only because every branch is a plain number. But if we tried to implement Verzani's version with the `error` we would run into an issue. To see why, we focus on a simple `ifelse` call with an `error` call inside it:

```julia
x = 3
ifelse(x == 0, error("0 is not in the domain"), 1)    # ERROR: 0 is not in the domain
x == 0 ? error("0 is not in the domain") : 1           # 1
```

`ifelse` is an ordinary function, and for any call `g(a, b, c)` `Julia` first works out the values of `a`, `b` and `c`, and only then calls `g` with them. So the `ifelse` line runs in this order:

1. `x == 0` is worked out: `false`.
2. `error("0 is not in the domain")` is worked out, which means running it, and it throws.
3. `1` and the call to `ifelse` are never reached.

The ternary is not a function call. Like `if`, it is syntax: `Julia` checks the condition first and runs only the branch it picks.

Verzani's `s(x)` written with `ifelse` therefore throws its error for every `x`:

```julia
s_ifelse(x) = ifelse(x < 0, -1, ifelse(x == 0, error("0 is not in the domain"), 1))
s_ifelse(3)    # ERROR: 0 is not in the domain
```

In Verzani's ternary chain the `error` runs only when `x` is $0$.

#### Pattern matching with Match.jl

`Julia` has no `switch` or `case` statement. The package [Match.jl](https://github.com/JuliaServices/Match.jl) (version 2.4.1) adds a `@match` macro:

```julia
using Match
m(x) = @match x begin
    x where x < 0 => -1
    0             => 0
    _             => 1
end
m.([-2, 0, 3])    # [-1, 0, 1]
```

The patterns are tried from the top, and the first one that matches gives the result. `_` matches anything, so it is the final `else`. `x where x < 0` binds the value to `x` and then tests the condition. The package README lists more patterns. Here are a few: `p1 || p2` for alternatives, ranges, `::T` for a type, and destructuring of tuples, arrays and structs. Destructuring is the main use for the package. A case table is its simplest use.

A literal pattern such as `0` is compared using `isequal`, not `==`. That gives one unexpected result:

```julia
m(0.0)     # 0: isequal(0.0, 0) is true
m(-0.0)    # 1: isequal(-0.0, 0) is false
f(-0.0)    # 0: the `if` version compares with ==, and -0.0 == 0 is true
```

`isequal` tells `-0.0` apart from `0`, while `==` does not. The differences between `=`, `==`, `isequal` and `~` make a return appearance in the chapter on polynomials.

### [`sign(x)` and $\lvert x \rvert / x$: casting](@id sign-and-abs-x-over-x)

Below are some details about `sign`, $\lvert x\rvert/x$ and casting created by Claude and edited by me. The results are from Julia 1.13.5.

Verzani notes that the sign function "is also defined by $\lvert x\rvert/x$". In `Julia` the two agree in value but not in type:

```julia
sign(-3)               # -1: an Int64
abs(-3) / -3           # -1.0: a Float64, since / between two integers always returns a float
Int64(abs(-3) / -3)    # -1: an Int64 again
```

`==` compares values, so `sign(-3) == abs(-3) / -3` is already `true`. `===` also requires the same type, so it is `false` until the cast: `sign(-3) === Int64(abs(-3) / -3)` is `true`.

At $x = 0$ the two part ways, as they do in the mathematics, where $\lvert x\rvert/x$ is undefined at $0$:

```julia
sign(0)              # 0
abs(0) / 0           # NaN
Int64(abs(0) / 0)    # InexactError: NaN has no integer value
```

For a floating point `x` no cast is needed: `sign(-2.5)` and `abs(-2.5) / -2.5` are both `-1.0`.

```julia
abs(-2.5) / -2.5 == sign(-2.5)      # true
```

#### Casting in `Julia`

`Int64(...)` above is a cast: a conversion of a value to another type. `Julia` has several forms, and they differ in what happens when the value has no exact equal in the new type:

| Form | What it does | Examples |
| :--- | :--- | :--- |
| `T(x)`, `convert(T, x)` | exact conversion, `InexactError` if there is no exact equal in `T` | `Int(3.0)` → `3`; `Int(3.5)`, `Int(1e20)`, `Int8(200)` and `Bool(2)` → `InexactError` |
| `floor(T, x)` | rounds down (toward $-\infty$), then converts | `floor(Int, 2.5)` → `2`, `floor(Int, -2.5)` → `-3` |
| `ceil(T, x)` | rounds up (toward $+\infty$), then converts | `ceil(Int, 2.5)` → `3`, `ceil(Int, -2.5)` → `-2` |
| `trunc(T, x)` | rounds toward zero (drops the fraction), then converts | `trunc(Int, 2.5)` → `2`, `trunc(Int, -2.5)` → `-2` |
| `round(T, x)` | rounds to the nearest integer, a tie to the even neighbour, then converts | `round(Int, 2.5)` → `2`, `round(Int, 3.5)` → `4`; without `T`, `round(3.7)` → `4.0` stays a float (so do `floor`, `ceil` and `trunc`) |
| `round(T, x, RoundNearestTiesAway)` | rounds to the nearest integer, a tie away from zero, then converts | `round(Int, 2.5, RoundNearestTiesAway)` → `3`, `round(Int, -2.5, RoundNearestTiesAway)` → `-3` |
| `round(T, x, RoundNearestTiesUp)` | rounds to the nearest integer, a tie up (toward $+\infty$), then converts | `round(Int, 2.5, RoundNearestTiesUp)` → `3`, `round(Int, -2.5, RoundNearestTiesUp)` → `-2` |
| `round(T, x, RoundUp)`, `round(T, x, RoundDown)`, `round(T, x, RoundToZero)` | the same as `ceil`, `floor` and `trunc` | `round(Int, -2.5, RoundDown)` → `-3`, `round(Int, -2.7, RoundToZero)` → `-2` |
| `x % T` | keeps the low bits, so the value wraps around | `200 % Int8` → `-56`, what a cast in C does without a warning |
| `float(x)` | converts to floating point | `float(3)` → `3.0` |
| `parse(T, s)`, `string(x)` | converts from and to text | `parse(Int, "42")` → `42`, `string(42)` → `"42"` |
| `Rational(x)` | the exact value the float holds, as a fraction; its denominator is a power of 2 | `Rational(0.1)` → `3602879701896397//36028797018963968`, `Rational(1/3)` → `6004799503160661//18014398509481984`, `Rational(0.5)` → `1//2`; `Rational(0.1) == 0.1` → `true`, the same number exactly |
| `rationalize(x)` | the simplest fraction within rounding error of the float, or within `tol` (tolerance) if you give one | `rationalize(0.1)` → `1//10`, `rationalize(1/3)` → `1//3`, `rationalize(0.333)` → `333//1000`, `rationalize(3.14159; tol = 0.01)` → `22//7`; `rationalize(0.1) == 0.1` → `false`, because $1/10$ is not the number the float stores |
| `big(x)` | converts to arbitrary precision | `big(2)^100` → `1267650600228229401496703205376` |

## Parameters

Below are some details about constants, parameters and `const` created by Claude and edited by me. The results are from Julia 1.13.5.

### Constants and parameters

In "Parameters, function context (scope), keyword arguments" and in "The `f(x,p)` style for parameterization", Verzani passes every fixed value of the trajectory as a parameter: `g`, `v0`, `theta` and `k`. He writes that Euler spoke of "constant quantities", and that "instead of 'constant quantities,' we use the name 'parameters.'" The two are not the same:

- A _parameter_ is a value that can differ from case to case, even if you usually pass the same one. A keyword default, as in `trajectory(x; g = 9.8, v0 = 200, theta = 45*pi/180, k = 1/2)`, covers the usual value.
- A _constant_ is a value fixed by nature or by definition. Nobody passes it in, and it belongs in a `const`.

In the trajectory, `v0`, `theta` and `k` are parameters. `g` is a constant, with a nuance that depends on the goal: the acceleration due to gravity at the Earth's surface lies between about 9.78 and 9.83 m/s², standard gravity is 9.80665 m/s² by definition, and on the Moon it is about 1.62 m/s². For a trajectory on the Moon, `g` becomes a parameter, and the named tuple handles that naturally. Here `trajectory` and `p` are the ones defined in the chapter, in "The `f(x,p)` style for parameterization":

```julia
trajectory(100, p)                     # 96.7577179163216
trajectory(100, (; p..., g = 1.62))    # 99.46403092086132
```

The `pi` in `theta = 45*pi/180` is already treated as a constant: nobody passes it in.

Earlier in the section Verzani writes "A typical means to do this would be to define constants" before `m, b = 2, 3`, and then redefines them as `m, b = 3, 2`. In the sense above, `m` and `b` are parameters held in global variables, not constants.

### `const` and "Avoid global variables"

`Julia` marks a global constant with `const`. There is no `.qmd` file in the book that uses `const`. So the note "Avoid global variables" reads as if any value defined outside a function slows the function down. It applies only to globals without `const` or a declared type (see the note at the end of this section). In general, a global variable can be bound to a value of any type at any time, so `Julia` cannot know its type when it compiles a function that reads it. That's why reading a global variable slows a function down. By contrast, `const` tells the compiler that the name keeps its value, so the type is known when a function that reads it is compiled. A plain assignment to it is refused; changing it takes a new `const` declaration, after which `Julia` compiles the functions that read it again.

Here are three versions of the trajectory, which differ only in where `g` comes from. Let's see how they perform:

```julia
g = 9.8           # a global variable
const gc = 9.8    # a global constant

traj_global(x; v0 = 200, theta = 45*pi/180, k = 1/2) =
    (a = v0*cos(theta); (g/(k*a) + tan(theta))*x + (g/k^2)*log(1 - k/a*x))

traj_const(x; v0 = 200, theta = 45*pi/180, k = 1/2) =
    (a = v0*cos(theta); (gc/(k*a) + tan(theta))*x + (gc/k^2)*log(1 - k/a*x))

function traj_p(x, p)    # Verzani's f(x, p) style
    (; g, v0, theta, k) = p
    a = v0*cos(theta)
    (g/(k*a) + tan(theta))*x + (g/k^2)*log(1 - k/a*x)
end
p = (g = 9.8, v0 = 200, theta = 45*pi/180, k = 1/2)

xs = range(0, 100, length = 10^6)
sum(traj_global(x) for x in xs) == sum(traj_const(x) for x in xs) == sum(traj_p(x, p) for x in xs)    # true
```

Each sum, timed after a first call:

| `g` comes from | return type `Julia` infers | 10⁶ calls | memory allocated |
| :--- | :--- | :--- | :--- |
| the global variable `g = 9.8` | `Any` | about 100 ms | 192 MB |
| the constant `const gc = 9.8` | `Float64` | about 17 ms | 16 bytes |
| the parameter tuple `p` | `Float64` | about 13 ms | 16 bytes |

The global variable makes the function about six times slower and allocates memory on every call. The constant and the parameter tuple are both fast. `const` also makes clear that this value is not meant to change, something not obvious if it's passed as a parameter. Verzani's choice has its own advantage: everything the function depends on is visible in the call.

!!! info "Typed globals"
    Since `Julia` 1.8 a global variable can also be declared with a type: `gt::Float64 = 9.8`. It can still be reassigned, but every value is converted to that type (`gt = 1` stores `1.0`, `gt = "a"` throws a `MethodError`), so the compiler knows its type when it compiles a function that reads it. A copy of `traj_global` that reads `gt` instead of `g` is inferred as `Float64` and runs as fast as `traj_const`: about 17 ms for the 10⁶ calls, with the same small allocation.

## Multiple dispatch

Below are some details about counting the methods of a function, types, promotion and keyword arguments created by Claude and edited by me. The results are from Julia 1.13.5. The counts depend on the versions of `Julia` and of the packages, so yours may differ.

### How many methods does `+` have?

Verzani writes that `methods(+)` shows "well over 100" methods when `Julia` is started. How many you see depends on what is loaded at that moment:

| Session | Methods of `+` | What was added |
| :--- | :--- | :--- |
| a script, with nothing loaded | 155 | 72 from `Base`, 83 from `LinearAlgebra` |
| the REPL | 190 | 35 from `Dates`, such as a date plus a number of months |
| the REPL after `using Pkg` | 192 | 2 from `Pkg` |
| then `using Calculus` | 942 | 750 from the packages it loads, 513 of them from `Nemo` |

`using Pkg` is often in a `startup.jl` file, so 192 can be the count in a REPL where you have loaded nothing yourself.

`using Calculus` loads `CalculusWithJuliaSquared`, which loads `Nemo`, a computer algebra package used for solving and factoring polynomials. `Nemo` has many number types of its own, and it adds methods of `+` for them and for combinations of them. It's still one function, `+`. Each package adds the methods for its own types, and nothing in `Base` has to change.

### Where are the package methods of `log`?

To keep the list short, the chapter shows the methods of `log` instead:

```julia
methods(log, (Number,), [Base, Base.Math, Base.MPFR, Base.MathConstants])
```

The text after it says that `Symbolics`, `IntervalArithmetic` and `ForwardDiff` each extend `log`. But this call lists 8 methods, and it still lists 8 even after `using Calculus`. The package methods do exist, it's just that the call leaves them out because of its two filters:

- The second argument, `(Number,)`, keeps only the methods that can take a single number.
- The third argument, the list of modules, keeps only the methods defined in those modules. All four belong to `Base`, so a method from a package never appears.

Here is what each filter hides:

| Call | Before `using Calculus` | After |
| :--- | :--- | :--- |
| `methods(log, (Number,), [Base, Base.Math, Base.MPFR, Base.MathConstants])` | 8 | 8 |
| `methods(log, (Number,))` | 8 | 12 |
| `methods(log)` | 25 | 72 |

Without the list of modules, four more methods appear after `using Calculus`:

| Method | Package | Kind of number |
| :--- | :--- | :--- |
| `log(a::Num)` | `Symbolics` | symbolic expressions |
| `log(d::ForwardDiff.Dual{T})` | `ForwardDiff` | dual numbers |
| `log(x::IntervalArithmetic.Interval{T})` | `IntervalArithmetic` | intervals |
| `log(x::Complex{<:IntervalArithmetic.Interval})` | `IntervalArithmetic` | complex numbers whose parts are intervals |

Without either filter, `methods(log)` also counts the methods that don't take a single number, such as the logarithm of a matrix, `log(A::AbstractMatrix)`, and the logarithm to a given base, `log(b, x)`.

### Abstract, concrete and composite types

In the `twotox` example Verzani mentions abstract, concrete and composite types. Abstract and concrete types are described in [Number Systems](03 Number Systems.md#Abstract-and-concrete-types).

A _composite type_ is a type made of named parts, called _fields_, each of which holds a value. It is defined with `struct`:

```julia
struct Point
    x::Float64
    y::Float64
end

p = Point(1, 2)    # Point(1.0, 2.0)
p.x                # 1.0
```

Some of the number types are composite too: a `Rational` has the fields `num` and `den`, and a `Complex` has `re` and `im`. Verzani says the distinction between abstract and concrete matters when constructing composite types. That's because the type of each field is declared in the `struct`. With a concrete type such as `Float64`, `Julia` knows exactly what `p.x` is when it compiles a function that reads it. With an abstract type such as `Real` it doesn't, and the function is slower. For more, see [Composite Types](https://docs.julialang.org/en/v1/manual/types/#Composite-Types) in the `Julia` manual.

### Promotion

The example defines three methods of `twotox`, for `Integer`, `Real` and `Complex`. Verzani then says that "the latter two are actually already done through `Julia`'s _promotion_ mechanism". What is that mechanism?

_Promotion_ is how `Julia` handles an operation on two numbers of different types: it converts both to a common type, then runs the operation again. Both runs are just ordinary multiple dispatch. The promoted run works because `Base` has a method for two numbers of the common type. `Base` has no method of `^` written for an `Int64` and a `Float64`, so `2^4.0` is handled by a general method, which is a single line:

```julia
^(x::Number, y::Number) = ^(promote(x, y)...)
```

Step by step:

1. `2^4.0` matches only this general method (since both fit the abstract type `Number`).
2. `promote(2, 4.0)` returns `(2.0, 4.0)`.
3. The method calls `^` again, now as `2.0^4.0`.
4. This time there is a method for two `Float64` values, and it returns `16.0`.

`+` and `*` have general methods of the same form. Thus the `promote` mechanism allows `Base` not to need a separate method for every pair of number types.

The common type is chosen by `promote_type`, which looks up small rules called `promote_rule`. These are methods too, so a package can add rules for its own types:

| Call | Result |
| :--- | :--- |
| `promote_type(Int64, Float64)` | `Float64` |
| `promote_type(Int64, Rational{Int64})` | `Rational{Int64}` |
| `promote_type(Rational{Int64}, Float64)` | `Float64` |
| `promote_type(Int64, ComplexF64)` | `ComplexF64` |

What Verzani means: the `Real` method, `twotox(x::Real) = (2.0)^x`, converts the `2` by hand where promotion would do it anyway: `2^4.0` and `twotox(4.0)` both return `16.0`. The `Complex` method is the same idea, although `Base` has its own methods for a real number to a complex power: `2^(4+0im)` and `twotox(4+0im)` both return `16.0 + 0.0im`.

### `2^-3` and `2^n`

The `Integer` method of `twotox` does change the result. It always returns a rational number, while the plain `2^x` behaves in three different ways:

| `x` | `2^x` | `twotox(x)` |
| :--- | :--- | :--- |
| `4` | `16`, an integer | `16//1` |
| `-3`, typed in the code: `2^-3` | `0.125`, a float | `1//8` |
| `-3`, the value of a variable: `n = -3; 2^n` | `DomainError` | `1//8` |

Promotion plays no part here, because both numbers are already `Int64`. An `Int64` raised to an `Int64` is expected to return an `Int64`, and $2^{-3} = 1/8$ is not an integer. So `2^n` throws an error.

The difference in the second row is that `Julia` can see the exponent in the code itself, before anything runs. An integer exponent typed as a numeric literal is not passed to `^` directly. `Julia` rewrites `2^-3` as a call to a special function, `Base.literal_pow`, which converts the `2` to a float when the exponent is negative, and so computes `2.0^-3`. In `2^n` the code shows only the name `n`, so `Julia` calls `^` with two integers.

If the exponent is a variable that may be negative, make the base a float or a rational, or cast the variable to a `Float64`:

```julia
n = -3
2.0^n           # 0.125
(2//1)^n        # 1//8
2^Float64(n)    # 0.125
```

The second form is what `twotox` uses.

### The perimeter as a parameter

In the example section named _An application of composition and multiple dispatch_ Verzani wants to show that multiple dispatch can be based on the number of arguments a function has, not just their type. So he creates an `Area` function that depends on one argument. In defining that function he hard codes the perimeter: `height(w) = (20 - 2*w)/2`, which is an unnatural way to define a function you will want to reuse. He then uses that one-argument function in `plot(Area, 0, 10)` and multiple dispatch chooses the correct function. Can we redefine this function so that it still can be used with only one argument, as in the plot, while making the function more flexible in defining the perimeter?

The keyword style he recommends in _Parameters, function context (scope), keyword arguments_ works here too:

```julia
Area(w, h) = w * h
height(w; P = 20) = (P - 2w)/2
Area(w; P = 20) = Area(w, height(w; P))

Area(5)            # 25.0
Area(10; P = 40)   # 100.0
```

`Area` still has two methods, one with two positional arguments and one with a single positional argument. Keyword arguments play no part in multiple dispatch choosing the method. So `plot(Area, 0, 10)` works as before, with the default perimeter of 20.

Even the default `P = 20` is artificial: it comes from this one problem, and there is no usual perimeter for a rectangle. In the real world you probably would not give a default at all, in either function:

```julia
height(w; P) = (P - 2w)/2
Area(w; P) = Area(w, height(w; P))
```

Then the perimeter must always be given, and `plot(Area, 0, 10)` throws an `UndefKeywordError`.

In either case, if you want to plot with a given perimeter you need to use an anonymous function: `plot(w -> Area(w; P = 40), 0, 20)`.

The perimeter has to be a keyword argument here, as the way we differentiate the two functions is by the number of positional arguments. If we attempted to define the function with the perimeter as the second argument, we would run into an issue:

```julia
Area(w, h) = w * h
height(w, P) = (P - 2w)/2
Area(w, P) = Area(w, height(w, P))   # replaces Area(w, h)

Area(5, 20)                          # StackOverflowError
```

`Julia` chooses a method by the number and the types of the positional arguments, not by their names. `Area(w, h)` and `Area(w, P)` both take two arguments of any type, so they are the same method, and the second definition replaces the first. `Area(w, P)` then calls itself again and again until `Julia` runs out of stack space.

## Other types of functions

Below are some details about generic functions, anonymous functions, operators, closures, reusing a returned function, `Fix` and the `do` notation created by Claude and edited by me. The results are from Julia 1.13.5.

### What is a generic function?

Verzani writes that `Julia` has both _generic_ and _anonymous_ functions. He touches on the subject earlier, in the section on multiple dispatch, where he calls `+` a generic function and its different implementations _methods_. But nowhere does he provide a definition.

The [developer documentation](https://docs.julialang.org/en/v1/devdocs/functions/) of `Julia` does give a definition:

> Every function in Julia is a generic function. A generic function is conceptually a single function, but consists of many definitions, or methods.

So a generic function is one function that can have several methods. `Julia` chooses which one to run from the arguments. `+`, `log`, `twotox` and `Area` are all generic functions. One method is enough, and more can be added later:

```julia
f(x) = x^2       # f (generic function with 1 method)
f(x, y) = x*y    # f (generic function with 2 methods)
```

### Generic and anonymous functions

The definition says that _every_ function is generic, so that includes the anonymous ones:

```julia
x -> x^2         # #2 (generic function with 1 method)
```

The `#2` is a name that `Julia` makes up for anonymous functions as they are created, so the number in the name you see may differ.

Perhaps Verzani would have been clearer had he made the distinction between named and anonymous functions. The practical differences between Verzani's two types of functions are:

| Question | `f(x) = x^2` | `a = x -> x^2` |
| :--- | :--- | :--- |
| What is the name? | `f` is the function's own name | `a` is a variable that holds a function with no name of its own |
| Can you add a method later? | yes: `f(x, y) = x*y` | no: `a(x, y) = x*y` throws an error, "cannot define function a; it already has a value" |
| Can you reuse the name for something else? | no: `f = 3` throws an error, "invalid assignment to constant" | yes: `a = 3` works |

You add a method to a named function by writing another definition using the same name. An anonymous function has no name to use, so it normally stays at one method. That is why it can take the place of a named function when one method is all you need, as in `plot(x -> x^2, 0, 2)`.

The warning box later in that section, which begins "Generic versus anonymous functions", makes the same contrast: it says that `Julia` has two types of functions, generic ones and anonymous ones. Read _generic_ there as _named_. What the box says about reusing names is correct, and the last two rows of the table show it: you can't give the name of a named function to something else, and you can't define a named function with a name that is already a variable.

### Is a function that returns a function an operator?

In mathematics an _operator_, as Verzani uses the word, turns a function into another function. That describes what goes in and what comes out, not how the function is defined, so an operator can be a named or an anonymous function. `shift_right` is an operator, because it takes the function `f` and returns a shifted one. It is a named function, and the function it returns is anonymous:

```julia
shift_right(f; c=0) = x -> f(x - c)    # shift_right (generic function with 1 method)

h(x) = x^2 - 2x
l = shift_right(h, c=3)                # an anonymous function, held by the variable l
l(5)                                   # 0, the same as h(2)
```

`Julia` also calls symbols such as `+` and `<` operators. That is a different use of the word: it's about how they are written, between their arguments.

### Is `shift_right_alt` an anonymous function?

Verzani introduces the arrow notation as a way to create anonymous functions, and then says that `shift_right` could have been defined as:

```julia
shift_right_alt(f; c=0) = x -> f(x-c)
```

It's easy to take this to mean that `shift_right_alt` is itself an anonymous function. It isn't. It is a named function that _returns_ an anonymous function. The line has two parts:

- The left side, `shift_right_alt(f; c=0) =`, defines a function named `shift_right_alt`.
- The right side, `x -> f(x-c)`, is the anonymous function that it returns.

`Julia` shows the difference:

```julia
h(x) = x^2 - 2x

shift_right_alt            # shift_right_alt (generic function with 1 method)
shift_right_alt(h, c=3)    # #3 (generic function with 1 method)
```

The same is true of `shift_right`. The arrow only replaces the inner `function(x) … end`. The outer function is named in both versions.

### What is a closure?

Verzani first mentions closures in a note box, before the section named _Closures_ further on. The box says that functions like `l` "that are returned by other functions also are called _closures_", which makes it sound as if being returned is what makes a function a closure. The reason he gives in the rest of the sentence is the one that matters: the function can use the context of the function that constructs it. The [manual](https://docs.julialang.org/en/v1/manual/methods/#Function-like-objects) of `Julia` describes closures as:

> inner functions that refer to their surrounding environment

So a closure is a function that keeps using variables from the place where it was created. `l` is a closure because it carries `f` and `c` with it:

```julia
shift_right_alt(f; c=0) = x -> f(x-c)
h(x) = x^2 - 2x

l = shift_right_alt(h, c=3)
l(5)       # 0

c = 100    # a different c, outside the function
l(5)       # still 0
```

Verzani also says that anonymous functions are used to create closures. They often are, but a closure can have a name too:

```julia
function shift_right_named(f; c=0)
    shifted(x) = f(x - c)
    return shifted
end

shift_right_named(h, c=3)(5)    # 0
```

_Anonymous_ is about a function not having a name, and _closure_ is about what the function carries with it. All four combinations are possible:

| Function | Named or anonymous? | Is it a closure? |
| :--- | :--- | :--- |
| `h(x) = x^2 - 2x` | named | no, it uses only its own argument |
| `x -> x^2` | anonymous | no, it uses only its own argument |
| `shifted`, created by `shift_right_named` | named | yes, it carries `f` and `c` |
| `l`, created by `shift_right_alt` | anonymous | yes, it carries `f` and `c` |

### Why assign the returned function to a variable?

In the warning box Verzani repeats that `Julia` has two types of functions, generic and anonymous. Going by the way `Julia`'s own documentation defines a generic function, that isn't strictly correct. The [manual](https://docs.julialang.org/en/v1/manual/functions/#man-anonymous-functions) says of an anonymous function: "Notice that the result is a generic function, but with a compiler-generated name". The choice the box describes is really between two styles of naming the anonymous function: a variable that holds an anonymous function and a named function:

```julia
shift_right(f; c=0) = x -> f(x - c)
h(x) = x^2 - 2x

l1 = shift_right(h, c=3)          # a variable that holds an anonymous function
l2(x) = shift_right(h, c=3)(x)    # a named function
shift_right(h, c=3)(5)            # 0
```

Verzani says that the second style (a named function) "is inefficient, so is not preferred". His contention is based on this: the variable `l1` calls `shift_right` once and keeps the function it returns, while the named function `l2` calls `shift_right` again every time you call `l2`. [As an aside, note Verzani uses the same name `l` for both]

The second style is also redundant. `shift_right(h, c=3)` is already a function that takes `x`, and `l2` only wraps a named function around it. If you want a named function for this one shift, `l2(x) = h(x - 3)` does the same directly.

#### What Verzani is trying to show

His steps are easier to follow without the warning box:

1. He starts with a named function in which everything is fixed: `g(x) = f(x - 3)`. It only works for this `f` and a shift of 3.
2. He then writes `shift_right(f; c=0)`, an operator that takes any function `f` and an adjustable shift `c`.
3. `shift_right` returns an anonymous function, `x -> f(x - c)`. It is a closure that carries the `f` and the `c` you chose. For another shift you call `shift_right` again and get a new closure.
4. He assigns the anonymous function to a variable, in his words "for later use".
5. What he leaves out showing is the last line in the code box above, which shows how to immediately call the returned function without assigning it to a variable. He does show it in his next example, with `secant(f,a,b)(3/2)`.

`shift_right` and the function it returns take different things:

| Call | Takes | Returns |
| :--- | :--- | :--- |
| `shift_right(h, c=3)` | a function, and the shift `c` | a function |
| `l1(5)` | a number | a number, `0`, the same as `h(5-3)` |

`l1(h)` is an error: `h` already went in (along with the `c`) when `shift_right` was called to create `l1`, so `l1` now expects a number only.

#### Why return a function and not a number?

If you only ever need a number, you don't need an anonymous function:

```julia
shifted(f, x; c=0) = f(x - c)
shifted(h, 5, c=3)            # 0
```

Returning a function pays off when something else needs a function, such as `plot`:

```julia
using Calculus                               # for plot

plot(shift_right(h, c=3), 0, 6)              # shift_right returns the function that plot needs
plot(x -> shifted(h, x, c=3), 0, 6)          # here you have to create it yourself
```

#### When is the variable useful?

You don't need the variable to call the function. As noted above `shift_right(h, c=3)(5)` also gives `0`. Verzani's example doesn't show what the variable is for, because he creates `l` and never uses it.

Calibrating thermometers is an example where it makes sense. A thermometer is rarely exact, so you test it once in ice water, which is 0 °C, and once in boiling water, which is 100 °C at sea level. The two readings give you a function that corrects every later reading:

```julia
function calibrate(ice, boiling)
    scale = 100 / (boiling - ice)
    reading -> scale * (reading - ice)
end

kitchen = calibrate(2, 97)      # shows 2 in ice water and 97 in boiling water
lab = calibrate(-1, 101)        # shows -1 and 101

kitchen(59)                     # 60.0, the corrected temperature
kitchen.([21, 40, 59, 78])      # [20.0, 40.0, 60.0, 80.0]
lab(40)                         # 40.19607843137255
```

The variable is useful here for three reasons:

- **You calibrate once and use the result many times.** `scale` is calculated once, when you create `kitchen`, and not again for every reading.
- **You can have several at once.** `kitchen` and `lab` both come from `calibrate`, each with its own fixed values.
- **The name means something.** `kitchen(59)` says which thermometer the reading came from. `calibrate(2, 97)(59)` gives the same number, but you would have to remember 2 and 97 for every reading.

The `secant` function in Verzani's next example works the same way. The correction is also a straight line through two known points, and `scale` is its slope.

#### Would you want to add methods to `kitchen`?

A named function lets you add methods and a variable doesn't, but that is hardly a reason to use the second style. `kitchen` does one thing, and anything more has a better place:

| What you want | Where it goes |
| :--- | :--- |
| correct many readings at once | nothing to add, use the dot: `kitchen.([21, 40, 59])` |
| calibrate in another way, for example from a list of test readings | a new method of `calibrate`, so that every thermometer can use it |
| do something with a corrected reading, for example convert it to Fahrenheit | a separate function: `fahrenheit(c) = 9c/5 + 32`, then `fahrenheit(kitchen(59))` gives `140.0` |

A method added to `kitchen` would work only for `kitchen`, and you would have to write it again for `lab`. The function worth extending is `calibrate`, the named function that creates them both.

### What is `specific_line` for?

Some of the points made in the previous section can be illustrated by Verzani's example. In the section named _Closures_ Verzani creates a function for a specific line:

```julia
mxplusb(x; m=0, b=0) = m*x + b
specific_line(m, b) = x -> mxplusb(x; m=m, b=b)
```

He stops there, without creating a line or using one, so it isn't clear what the example is good for. `specific_line` isn't itself a line. It is the function that creates lines, just as `calibrate` creates `kitchen` and `lab` in the section above. What is missing is a line that means something, for example the price of a taxi ride that costs 12 to start and 3 for every kilometer:

```julia
taxi = specific_line(3, 12)     # the line 3x + 12
taxi(10)                        # 42, the price of 10 kilometers
taxi.([5, 10, 20])              # [27, 42, 72]
```

Now the variable is useful. The name `taxi` says what the line stands for, and you can have another line, with its own `m` and `b`, for a different taxi company. One reason that applied to `kitchen` doesn't apply here: `calibrate` calculates `scale` once and keeps it, while `specific_line` has nothing to calculate. It only keeps `m` and `b`.

#### Is `mxplusb` an extra step?

For this example, yes. You can write the formula directly in the function that is returned and then move forward as before:

```julia
direct_line(m, b) = x -> m*x + b
taxi = direct_line(3, 12)       # the line 3x + 12
taxi(10)                        # 42
taxi.([5, 10, 20])              # [27, 42, 72]
```

Verzani doesn't say why he goes through `mxplusb`. It was already defined earlier in the chapter, as an example of a function with parameters, and here he shows how to turn such a function into one that takes only `x`. That is worth doing when the function with parameters already exists and its formula is longer than `m*x + b`: you use it as it is and don't write the formula a second time.

A function of `x` alone is what `plot` needs:

```julia
using Calculus                  # for plot

plot(taxi, 0, 20)               # the price for 0 to 20 kilometers
```

### `Fix2`: one trajectory for Earth, one for Mars

Verzani mentions that `Base.Fix2` is helpful with the `f(x, p)` form, but doesn't give an example. `Base.Fix2(f, p)` takes a function of two arguments and returns a function of one, with the second argument fixed as `p`. So it is another way to give a function its fixed values, without a `const`. Here it is with the trajectory:

```julia
function trajectory(x, p)
    (; g, v0, theta, k) = p
    a = v0 * cos(theta)
    (g/(k*a) + tan(theta))*x + (g/k^2)*log(1 - k/a*x)
end

p = (g = 9.8, v0 = 200, theta = 45*pi/180, k = 1/2)

earth = Base.Fix2(trajectory, p)
mars = Base.Fix2(trajectory, (; p..., g = 3.73))    # the same values, except for g

earth(100)    # 96.7577179163216, the same as trajectory(100, p)
mars(100)     # 98.76594773753872
```

Only `g` is changed here, to show what gravity does. The 3.73 m/s² is the mean surface gravity in NASA's [Mars Fact Sheet](https://nssdc.gsfc.nasa.gov/planetary/factsheet/marsfact.html). On Mars the air resistance `k` would be different too.

`earth` and `mars` each take only `x`, so you can plot them together:

```julia
using Calculus    # for plot

plot(earth, 0, 250, label = "Earth")
plot!(mars, 0, 250, label = "Mars")
```

#### How is this different from `const`?

| Question | `const gc = 9.8` | `Base.Fix2(trajectory, p)` |
| :--- | :--- | :--- |
| What is fixed? | the value of a name, for every function that reads it | the second argument, for this one function |
| Can you have Earth and Mars at once? | not with one name: you need a second constant, and a second function that reads it | yes, `earth` and `mars` use the same `trajectory` |
| When does it suit? | the value is the same everywhere | the value differs from case to case |

When the value differs from case to case, `Fix2` is the better solution:

- **You write the formula once.** With `const` you would need `g_earth` and `g_mars`, and a copy of `trajectory` for each. With `Fix2` a third planet is one more line.
- **You can see what the function depends on.** `trajectory` gets everything through `p`, while a function that reads a `const` depends on something defined elsewhere.
- **You can fix all the values together.** `p` holds `v0`, `theta` and `k` as well as `g`, so a different launch angle on Mars is also one more line.

`const` remains the simpler choice for a value that never changes, such as the speed of light. There is nothing to choose, so there is no reason to pass it in.

These advantages come partly from Verzani's `f(x, p)` form: passing `p` is what saves you the copies of `trajectory`, and `Fix2` then turns it into a function of `x` alone, which you can name and plot.

#### Is it the same as a closure?

In effect, yes. `earth` does what the function returned by `fix_p(p) = x -> trajectory(x, p)` does: it carries `p` with it. Giving `p` a new value afterwards doesn't change `earth`:

```julia
earth = Base.Fix2(trajectory, p)
direct = x -> trajectory(x, p)    # reads the global variable p each time you call it

p = (; p..., g = 1.62)            # g on the Moon

earth(100)                        # 96.7577179163216, still Earth
direct(100)                       # 99.46403092086132, now the Moon
```

`direct` looks like it does the same thing, but it wasn't created inside another function, so it has no `p` of its own.

#### When `Fix2` doesn't work

`Fix2` fixes the second _positional_ argument. Verzani's first version of the trajectory has only one, `x`. Everything after the semicolon is a keyword argument, and `Fix2` can't fix those. Here is his function, renamed `trajectory_kw` to keep it apart from the one above:

```julia
function trajectory_kw(x; g = 9.8, v0 = 200, theta = 45*pi/180, k = 1/2)
    a = v0 * cos(theta)
    (g/(k*a) + tan(theta))*x + (g/k^2)*log(1 - k/a*x)
end

Base.Fix2(trajectory_kw, 3.73)(100)      # MethodError: there is no second positional argument
```

For this version you write the function of `x` yourself:

```julia
earth = x -> trajectory_kw(x; g = 9.8)
mars = x -> trajectory_kw(x; g = 3.73)

earth(100)    # 96.7577179163216
mars(100)     # 98.76594773753872
```

The results are the same as with `Fix2`. The other values, `v0`, `theta` and `k`, come from the defaults.

#### Fixing a third argument with `Fix`

The first example changed only `g`, although the air resistance `k` is different on Mars too. Suppose the trajectory takes both as positional arguments, `g` second and `k` third:

```julia
function trajectory_gk(x, g, k; v0 = 200, theta = 45*pi/180)
    a = v0 * cos(theta)
    (g/(k*a) + tan(theta))*x + (g/k^2)*log(1 - k/a*x)
end
```

`Fix2` can fix `g`, but not `k`. Verzani mentions in a note that since `Julia` 1.12 `Fix` can fix an argument in any position. You put the position in braces, so `Base.Fix{3}` fixes the third argument, and `Base.Fix2` is another name for `Base.Fix{2}`:

```julia
thin_air = Base.Fix{3}(trajectory_gk, 0.01)    # k is fixed, x and g are left
thin_air(100, 3.73)                            # 99.06308070768523
```

To get a function of `x` alone, fix `g` as well:

```julia
earth = Base.Fix2(Base.Fix{3}(trajectory_gk, 0.5), 9.8)
mars = Base.Fix2(Base.Fix{3}(trajectory_gk, 0.01), 3.73)

earth(100)    # 96.7577179163216, as before
mars(100)     # 99.06308070768523, it was 98.76594773753872 with the k of the Earth
```

The atmosphere of Mars is much thinner than ours, so `k` should be much smaller there, but the 0.01 is made up for this example. It isn't a measured value.

The order matters. Once `g` is fixed, only `x` and `k` are left, so `k` is now the second argument and `Fix{3}` no longer finds a third:

```julia
Base.Fix{3}(Base.Fix2(trajectory_gk, 3.73), 0.01)(100)    # ArgumentError: expected at least 2 arguments to `Fix{3}`, but got 1
Base.Fix2(Base.Fix2(trajectory_gk, 3.73), 0.01)(100)      # 99.06308070768523
```

With two values to fix, `x -> trajectory_gk(x, 3.73, 0.01)` is easier to read. And with Verzani's `f(x, p)` form you don't need `Fix{3}` at all: `g` and `k` are both in `p`, so one `Fix2` fixes them together as follows:

```julia
function trajectory(x, p)
    (; g, v0, theta, k) = p
    a = v0 * cos(theta)
    (g/(k*a) + tan(theta))*x + (g/k^2)*log(1 - k/a*x)
end

p = (g = 9.8, v0 = 200, theta = 45*pi/180, k = 1/2)

earth = Base.Fix2(trajectory, p)
earth(100)    # 96.7577179163216
mars = Base.Fix2(trajectory, (; p..., g = 3.73, k = 0.01))
mars(100)     # 99.06308070768523
```

### How does the `do` notation work?

Verzani's example of the `do` notation writes two lines to a file:

```julia
open("somefile.txt", "w") do io
    write(io, "Four score and seven\n")
    write(io, "years ago...\n")
end
```

The `\n` at the end of each string is a line break. Verzani leaves it out, and since `write` doesn't add one itself, his version puts everything on one line: `Four score and sevenyears ago...`.

He says that the lines are in the body of an anonymous function and that `io` is its argument. What he doesn't show is why they have to be in a function, and where `io` comes from.

#### Why are the two lines inside a function?

They don't have to be. You can write them as the next lines after `open`, but then you must close the file yourself:

```julia
io = open("somefile.txt", "w")
write(io, "Four score and seven\n")
write(io, "years ago...\n")
close(io)
```

With `do`, `open` closes the file for you, so it has something to do both before and after your two lines. If they were ordinary lines following `open`, it would already have finished and couldn't close anything after them. So you give it your lines as a function, and `open` calls that function between opening the file and closing it.

#### Where does `io` come from?

`open` creates it and passes it to your function. This is how `Julia` itself defines the method that takes a function, with comments added. Only read this block, don't run it (the reason is below):

```julia
function open(f::Function, args...; kwargs...)
    io = open(args...; kwargs...)    # opens the file, which creates the handle
    try
        f(io)                        # calls your function with the handle
    finally
        close(io)                    # always runs, even if your function throws an error
    end
end
```

Why shouldn't you run it? `open` belongs to `Base`, the part of `Julia` that is loaded automatically. Writing `function open(…)` yourself doesn't add a method to that `open`. It creates a new function with the same name, which hides the real one. Yours has only this one method, so its first line, which calls `open` with just the file name and the mode, no longer finds a method that opens a file:

```julia
open("somefile.txt", "w")    # after running the block: MethodError: no method matching open(::String, ::String)
```

The real one is still there as `Base.open`, and restarting `Julia` brings the normal `open` back.

The `io` after `do` is the parameter of your anonymous function, like the `x` in `x -> x^2`. It gets its value when `open` calls `f(io)`. You choose the name, so `do file` works too, if you then write `write(file, …)`.

`Julia` has other handles that you can write to or read from. They differ in where they lead and who creates them:

| Handle | Where it leads | Who creates it |
| :--- | :--- | :--- |
| `stdout`, `stderr`, `stdin` | normally the terminal | `Julia`, when it starts |
| `IOBuffer()` | memory | you |
| `open("somefile.txt", "w")` | that file | `open`, when you call it |

#### Writing the function without `do`

You can also write the anonymous function with an arrow and pass it as the first argument. An arrow takes only one expression, so you need `begin … end` to make one expression out of the two lines:

```julia
open(io -> begin
    write(io, "Four score and seven\n")
    write(io, "years ago...\n")
end, "somefile.txt", "w")
```

Another way is to use the word `function` and leave out the name:

```julia
open(function (io)
    write(io, "Four score and seven\n")
    write(io, "years ago...\n")
end, "somefile.txt", "w")
```

Both write the same file as the version with `do`, but the function now stands in the middle of the call: `"somefile.txt", "w"` comes after its `end`, far from the `open` it belongs to. With `do`, the call stays together on the first line and the function follows it. `do io` takes the place of `io -> begin`, and `Julia` passes the function to `open` as the first argument, even though you write it last.

The function doesn't have to be anonymous. A named one can be used again, for example with a different handle:

```julia
function write_lines(io)
    write(io, "Four score and seven\n")
    write(io, "years ago...\n")
end

open(write_lines, "somefile.txt", "w")    # writes the two lines to the file
write_lines(stdout)                       # shows them on the screen
```

## Function application

Below are some details about piping with anonymous functions and about where else pipes are used created by Claude and edited by me. The results are from Julia 1.13.5.

### Is Verzani's `clamp` pipe one function or two?

#### What is the `clamp` function?

The name is older than `Julia`. The [RenderMan specification](https://groups.csail.mit.edu/graphics/classes/6.838/S97/rispec31_4.pdf) of 1989, from the film studio Pixar, already has a function `clamp(a, min, max)` for computer graphics. It says that:

> clamp clips its first argument so that it lies between min and max

A clamp is a tool that holds something tightly between two jaws, so that it can't move past either of them. This visual image is likely the source of the name, and it would suit a film studio like Pixar, although I don't know whether they were the first to use it. So think of the function this way: `min` and `max` are the "jaws", and the result can't be outside them. Graphics needs this function often, for example to keep the brightness of a color within the range that a screen can show.

The `Julia` function `clamp(x, lo, hi)` does the same using `lo` for `min` and `hi` for `max`. The documentation of `Julia` uses the word in this way too, as a verb: "Clamp `x` to lie within range `r`" where `r` is a range of integers, `lo:hi`.

#### Verzani's version with pipes

Verzani shows how to do the same with pipes and anonymous functions:

```julia
x, lo, hi = -10, -5, 5
x |> x -> max(x, lo) |> x -> min(x, hi)    # -5
```

This looks like three steps in a row, but everything after the first `->` is the body of one function, including the second `|>`. If you leave out the `x |>` at the start, `Julia` shows that there is only one:

```julia
x -> max(x, lo) |> x -> min(x, hi)         # #15 (generic function with 1 method), your number may differ
```

So the `x |>` at the start passes `x` to this one function. Inside it, `max(x, lo)` is calculated first and then piped into the second function, `x -> min(x, hi)`. The two `x`s are different variables: the first is the number you pass in, and the second is the result of `max(x, lo)`. Different names make that easier to see:

```julia
x |> x -> max(x, lo) |> y -> min(y, hi)    # -5
```

To get two separate functions, one after the other, put each in parentheses:

```julia
x |> (x -> max(x, lo)) |> (x -> min(x, hi))    # -5
```

All of these give the same results as `clamp`. Verzani's second version, `x |> Base.Fix2(max, lo) |> Base.Fix2(min, hi)`, has no arrows, so there the steps do run one after the other without parentheses.

### Where else are pipes used?

Passing the result of one step on to the next, also called _chaining_, is a common pattern in data processing. You start with the data and read the steps in the order in which they happen.

The Linux and macOS command line does this with `|`. Here the file `fruit.txt` has one fruit on each line, and the command counts how often each one occurs, with the most frequent first:

```bash
sort fruit.txt | uniq -c | sort -r
#    3 pear
#    2 apple
#    1 fig
```

In `Julia` you will often see it in data analysis with the [DataFrames](https://dataframes.juliadata.org/stable/) package, which you have to install to run this example:

```julia
using DataFrames

sales = DataFrame(fruit = ["pear", "apple", "pear", "fig"], price = [3, 2, 4, 5])

sales |>
    (d -> subset(d, :price => ByRow(>(2)))) |>       # keep the rows with a price above 2
    (d -> groupby(d, :fruit)) |>                     # put the rows of each fruit together
    (d -> combine(d, :price => sum => :total))       # add up the prices of each fruit
# pear   7
# fig    5
```

Each step needs an anonymous function, because `subset`, `groupby` and `combine` take the data and something else as well. It is the same problem as with `max` and `lo` above. That is why packages such as `Chain.jl`, which Verzani mentions, are popular for this kind of work: they pass the data to each step for you.

## CWJSN functions: Questions

Values marked * were not in my REPL session; they were added afterwards by Claude to complete the comparison. As always, try to answer on your own before looking at the answers.

| Q | Question (CWJSN) | My Julia → result | Answer | Why |
| :--- | :--- | :--- | :--- | :--- |
| 1 | State the domain and range of $f(x) = \lvert x + 2\rvert$ | answered by reasoning, not run | Domain is all real numbers, range is all non-negative numbers | every real $x$ has an absolute value, which is never negative, and every $y \ge 0$ is reached, at $x = y - 2$. So a range of all real numbers is too large. A domain of only non-negative numbers is too small: $x = -5$ gives $\lvert -5 + 2\rvert = 3$ |
| 2 | State the domain and range of $f(x) = 1/(x-2)$ | answered by reasoning, not run | Domain is all real numbers except $2$, range is all real numbers except $0$ | at $x = 2$ you would divide by 0, and 1 divided by a number is never 0. Every other $y$ is reached, at $x = 2 + 1/y$. The choice with all real numbers for both leaves out neither exception. The two choices with non-negative domains leave out numbers that are allowed: $x = -1$ gives $-1/3$ |
| 3 | Which of these functions has a domain of all real $x$, but a range of $x > 0$: $2^x$, $1/x^2$, $\lvert x\rvert$ or $\sqrt{x}$? | answered by reasoning, not run | $f(x) = 2^x$ | $2^x$ is defined for every $x$ and always positive: for a negative $x$ it is a fraction, as in $2^{-10} = 1/1024$. $1/x^2$ has the right range, but isn't defined at 0. $\lvert x\rvert$ has the right domain, but is 0 at 0. $\sqrt{x}$ fails on both: it needs $x \ge 0$, and it is 0 at 0 |
| 4a | From the graph, what is the domain of the `floor` function? | answered by reasoning, not run | The entire real line | every number can be rounded down, integers included: `floor(3)` → `3`\*. On the graph, each bar begins with a filled point, so no $x$ is left out |
| 4b | From the graph, what is the range of the `floor` function? | answered by reasoning, not run | The integers | the bars lie only at whole-number heights, and every integer $k$ is reached, since `floor(k)` is `k`. A number such as 2.5 is never a result. At the moment the chapter's page marks this answer as incorrect and accepts "The entire real line", which is a mistake in the page |
| 5 | Which of these commands will make a function for $f(x) = \sin(x + \pi/3)$: `f = sin(x + pi/3)`, `function f(x) = sin(x + pi/3)`, `f(x)  = sin(x + pi/3)`, `f: x -> sin(x + pi/3)` or `f x = sin(x + pi/3)`? | `f = sin(x + pi/3)` → `ERROR: UndefVarError: x not defined in Main`\*; `function f(x) = sin(x + pi/3)` → `ERROR: ParseError` (unexpected `=`)\*; `f: x -> sin(x + pi/3)` → `ERROR: UndefVarError: f not defined in Main`\*; `f x = sin(x + pi/3)` → `ERROR: ParseError` (extra tokens after end of expression)\* | `f(x)  = sin(x + pi/3)` | the short form is the name, the argument in parentheses, `=` and the body. `f = …` calculates a number and needs an `x` that already has a value. `function` goes with a body that closes with `end`, without the `=`. `f: x -> …` is mathematical notation: `Julia` reads the colon as a range that starts at `f` |
| 6 | Which of these commands will create a function for $f(x) = (1 + x^2)^{-1}$: `f(x) = (1 + x^2)^(-1)`, `function f(x) = (1 + x^2)^(-1)`, `f(x) := (1 + x^2)^(-1)`, `f[x] =  (1 + x^2)^(-1)` or `def f(x): (1 + x^2)^(-1)`? | `f(x) := (1 + x^2)^(-1)` → `ERROR: syntax: unsupported assignment operator ":="`\*; `f[x] = (1 + x^2)^(-1)` → `ERROR: UndefVarError: x not defined in Main`\*; `def f(x): (1 + x^2)^(-1)` → `ERROR: ParseError` (extra tokens after end of expression)\* | `f(x) = (1 + x^2)^(-1)` | as in Q5. Square brackets are for the entries of a container, so `f[x] = …` tries to change entry `x` of `f`. `def` is how `Python` defines a function |
| 7 | Will `phone_plan(x) = x < 500 ? 30.0 : 30 + 0.10 * (x-500)` create a function that is $30$ for $x < 500$ and $30 + 0.10 \cdot (x-500)$ otherwise? | `phone_plan(50)`, `phone_plan(499)` and `phone_plan(500)` → `30.0`; `phone_plan(501)` → `30.1`; `phone_plan(505)` → `30.5`; with parentheses added, `phone_plan(x) = x < 500 ? 30.0 : (30 + 0.10) * (x-500)`: `phone_plan(500)` → `0.0` | Yes | `*` binds more tightly than `+`, so the last part means `30 + (0.10 * (x-500))`, as in the formula. My second version shows what the function is _not_ doing: there the whole `30.1` is multiplied by `x-500`, which is 0 at 500. The two versions agree at 501, where `x-500` is 1, so it takes 505 to tell them apart: the second version would give 150.5 |
| 8 | `max(0, x)` is `0` if `x` is negative, but otherwise takes the value of `x`. Is `a_max(x) = x < 0 ? x : 0.0` the same? | the corrected version, `a_max(x) = x < 0 ? 0.0 : x`: `a_max(10)` → `10`, `a_max(-10)` → `0.0`; the chapter's version: `a_max(10)` → `0.0`\*, `a_max(-10)` → `-10`\* | No | the chapter's version has the two results the wrong way round: it keeps the negative numbers and turns the positive ones into 0 |
| 9a | Does `a_normal(x; mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)` implement the normal distribution, with the default values $\mu = 0$ and $\sigma = 1$? | answered by reasoning, not run | Yes | the body is the chapter's formula written in `Julia`, and the defaults are after the semicolon. In this formula $\sigma$ stands where the variance usually does, so it is not the standard deviation |
| 9b | What value of $\mu$ is used if the function is called as `f(x, sigma=2.7)`, as `f(x, mu=70)` and as `f(x, mu=70, sigma=2.7)`? | answered by reasoning, not run | 0, 70 and 70 | you read it off the call: if `mu` is given, that value is used, and if not, the default. Keyword arguments are matched by name, so their order doesn't matter: `a_normal(1, sigma=2.7, mu=70) == a_normal(1, mu=70, sigma=2.7)` → `true`\*. The chapter writes `f`, the name in the formula, but to run the calls you need the name in the code, `a_normal` |
| 10a | With a comma in place of the semicolon, `C(x, mu=0, sigma=1) = …`, what value of `mu` is used by `C(1, 70, 2.7)`, by `C(1, 70)` and by `C(1)`? | `C(x, mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)` → `C (generic function with 3 methods)`; the calls answered by reasoning, not run | 70, 70 and 0 | these are positional arguments, so `mu` is always the second one. See [How many methods default values create](#How-many-methods-default-values-create) below |
| 10b | Will the call `C(1, mu=70)` use a value of `70` for `mu`? | `C(1, mu=70)` → `ERROR: MethodError: no method matching C(::Int64; mu::Int64)`, `This method does not support all of the given keyword arguments (and may not support any).` | No, there will be an error that the function does not accept keyword arguments | the name of a positional argument can't be used in the call. To set `mu`, write `C(1, 70)` |
| 11 | `klamp(x, a, b) = x < a ? a : (x > b ? b : x)` mirrors the built-in `clamp`. Can you tell what it does? | `klamp(5, 1, 5)` → `5`; `klamp(3, 1, 5)` → `3`\*; `klamp(5, 6, 10)` → `6`; `klamp(5, 0, 4)` → `4` | If `x` is in `[a,b]` it returns `x`, otherwise it returns `a` when `x` is less than `a` and `b` when `x` is greater than `b` | the results `6` and `4` rule out the choice with `NaN`. They also rule out `max(min(x,a),b)`, which gives `10`\* for `klamp(5, 6, 10)`: it has `a` and `b` the wrong way round, and `max(min(x,b),a)` would be right. See also [Is Verzani's `clamp` pipe one function or two?](#Is-Verzani's-clamp-pipe-one-function-or-two?) |
| 12 | What happens if you forget the extra parentheses in `(sin ∘ cos)(pi/4)` and call `sin ∘ cos(pi/4)`? | `(sin ∘ cos)(pi/4)` → `0.6496369390800625`; `sin ∘ cos(pi/4)` → `sin ∘ 0.7071067811865476`; `(sin ∘ cos(pi/4))(1)` → `ERROR: MethodError: objects of type Float64 are not callable.` | You get a `generic` function, but this won't be callable. If tried, it will give a method error | `cos(pi/4)` is calculated first, and `∘` then joins `sin` to that number without checking that it is a function. So creating the composition works, and only calling it fails. At the moment the chapter's page accepts "You get a `MethodError`" instead, but as you see, the line itself gives no error. The chapter's note then uses `sc = sin ∘ cos`: see [Reusing the name of a function](#Reusing-the-name-of-a-function) below |
| 13 | What is the value of `1 \|> sin \|> cos`? | `1 \|> sin \|> cos` → `0.6663667453928805`; `cos(sin(1))` → `0.6663667453928805`\*; `sin(cos(1))` → `0.5143952585235492` | It is `0.6663667453928805`, the same as `cos(sin(1))` | a pipe works from left to right, so `sin` is applied first. In a composition the function on the right is applied first, so the same calculation is `(cos ∘ sin)(1)` |
| 14 | What is output by `fn = !iseven` followed by `fn(3)`? | `fn = !iseven` → `!iseven`; `fn(3)` → `true`; as a named function, `fn(x) = !iseven(x)`: `fn(3)` → `true` | `true` | 3 is not even. The two versions use `!` differently: `!iseven` turns the function into a new function, while `!iseven(x)` calls `iseven` first and reverses its result. The first is useful when you pass it on to another function: `filter(!iseven, 1:6)` → `[1, 3, 5]`\* |
| 15a | Repeat the secant method two more times to find a better approximation for $\sqrt{2}$. What is the value of `c` found? | `c = secant_intersection(f, a, b)` → `4//3`; `d = secant_intersection(f, c, b)` → `7//5`; `e = secant_intersection(f, c, d)` → `58//41`; using 2 again, `secant_intersection(f, d, b)` → `24//17` | `58//41` | each step uses the last two points, not the first ones again: see [Which two points the secant method uses](#Which-two-points-the-secant-method-uses) below |
| 15b | How small is the value of $f(c)$ for this value? | `f(e)` → `2//1681`; `float(f(e))` → `0.001189767995240928` | 0.00119 | the fraction shows more than the decimal: $58^2 = 3364$ is just 2 more than $2 \cdot 41^2 = 3362$, and $41^2 = 1681$ |
| 15c | How close is this answer to the true value of $\sqrt{2}$? | `e - sqrt(2)` → `0.00042058396836819334` | about 4 parts in 10,000 | you can read it off: the 4 is in the fourth decimal place. "This answer" means `c` (my `e`), not $f(c)$ from the question before. The other choices are the distances at other steps: 8 parts in 100 for `4//3`, 1 part in 100 for `7//5`, and 2 parts in 1,000,000 for `816//577`, one step further |
| 16 | Which of these solutions is **not** helpful if `h` and `g` are already defined: `f = h - g`, `f(x) = h(x) - g(x)` or `x -> h(x) - g(x)`? | with `h(x) = 3-x` and `g(x) = x^2`: `z = x -> h(x) - g(x)`: `z(3)` → `-9`; `f(x) = h(x) - g(x)`: `f(3)` → `-9`; `q = h - g` → `ERROR: MethodError: no method matching -(::typeof(h), ::typeof(g))` | Just use `f = h - g` | `-` has methods for numbers, but none for two functions. In the other two, `h(x)` and `g(x)` are calculated first, so `-` gets two numbers. `!iseven` in Q14 does work, because `!` has a method for a function. For what the difference is used for, see [Solving `h(x) = g(x)` with the difference](#solving-h-equals-g) below |
| 17a | With a telescope, stars of magnitude 10 can be seen. How many stars are visible in the sky with such a telescope? | `N(6) * total_square_degrees` → `5047.253627524539`; `n_10 = N(10)` → `8.128305161640986`; `n_10 * total_square_degrees` → `335316.6578566303` | about 335,317 | $N(m)$ is the number of stars in one square degree, so you multiply by the number of square degrees in the whole sky: see [What is a square degree?](#what-is-a-square-degree) below. That is about 66 times as many stars as the 5047 you can see without a telescope |
| 17b | A photograph of a star cluster covers 5 square degrees. The cluster contains stars of magnitude between 11 and 15, and the photograph shows 5237 stars. What did the astronomer estimate? | `n_11 = N(11)` → `21.607275033932893`; `n_15 = N(15)` → `716.143410212902`; `expected = (n_15 - n_11) * 5` → `3472.680675894846`; `5237 - expected` → `1764.319324105154` | about 1764 | $N(15)$ also counts the stars brighter than magnitude 11, so you subtract $N(11)$. The question itself makes little sense: see [What is wrong with the star cluster question?](#What-is-wrong-with-the-star-cluster-question?) below |
| 17c | If a star of magnitude 5 difference is 100 times brighter, what is the scale of the logarithm? | answered by reasoning, not run | $\sqrt[5]{100}$ | $\log_a(100x) - \log_a(x) = \log_a(100x/x) = \log_a(100)$, because subtracting logarithms means dividing the numbers inside. So $\log_a(100) = 5$, which means $a^5 = 100$. `100^(1/5)` → `2.51188643150958`\*: each step of one magnitude is about 2.5 times in brightness. The other choices are too big: `5^5` → `3125`\*, and $\sqrt{100} = 10$ gives `10^5` → `100000`\* |
| 18a | The range of $f(x) = x^2 + 2$ can easily be identified. Does the bound computed with `IntervalArithmetic` match exactly? | `ab = IntervalArithmetic.interval(-Inf, Inf)` → `(-∞, ∞)_dac`; `u(x) = x^2 + 2`; `u(ab)` → `[2.0, ∞)_dac_NG` | Yes | $x^2$ is never negative and reaches every number from 0 up, so the range is $[2, \infty)$. For the letters after the interval, see [What do the letters after an interval mean?](#What-do-the-letters-after-an-interval-mean?) below |
| 18b | Does `sin(0..pi)` **exactly** match the interval of $[0,1]$? | `ab = IntervalArithmetic.interval(0, pi)` → `[0.0, 3.1416]_com`; `sin(ab)` → `[-3.21625e-16, 1.0]_com`; as the chapter writes it, `sin(0..pi)` → `ERROR: MethodError: no method matching sin(::ClosedInterval{Float64})`\* | No | the lower end is a tiny bit below 0. The chapter's own line doesn't run, because `0..pi` makes a set and not an interval of the package `IntervalArithmetic`, as the chapter itself explains |
| 18c | Guess why or why not? | `sin(3.1415926535897936)` → `-3.216245299353273e-16`\* | It does not. The bound found is a provably known bound. The small deviation is due to the possible errors in evaluation of the `sin` function near the floating point approximation of `pi` | the other choice says that it does match, so 18b rules it out. But the deviation comes from $\pi$ and not from `sin`: see [Why does the interval for `sin` start below 0?](#why-does-the-interval-for-sin-start-below-0) below |
| 18d | Make a graph of $f(x) = x^x$. Does the interval found above provide a nearly exact estimate of the true range? | `f(x) = x^x`; `I = IntervalArithmetic.interval(0, Inf)` → `[0.0, ∞)_dac`; `f(I)` → `[0.0, ∞)_trv`; `plot(f, 0, 2)`\* | No | on the graph the curve doesn't come near 0: its lowest point is about 0.69. The end of the graph has to be small, since with 10 you see nothing of this: $10^{10}$ is ten billion |
| 18e | Any thoughts on why? | chosen by elimination, not run | The guarantee of `IntervalArithmetic` is a _bound_ on the interval, not the _exact_ interval. In the case where the variable `x` appears more than once, it is treated formulaically as an _independent_ quantity … This is the "dependence problem" in interval arithmetic | the other choice says that the interval is nearly exact, so 18d rules it out. For what the answer means, see [What is the dependence problem?](#What-is-the-dependence-problem?) below |

### How many methods default values create

The chapter says that `B(w, h=5) = w * h` "Actually creates two functions". In `Julia`'s terms it is one function with two methods, and two is only the count for one default value. The rule is one method for each default value, plus one for the call that gives every argument:

```julia
B(w, h=5) = w * h              # B (generic function with 2 methods)
C(x, mu=0, sigma=1) = 1/sqrt(2pi*sigma) * exp(-(1/2)*(x-mu)^2/sigma)
                               # C (generic function with 3 methods)
```

The three methods of `C` are `C(x)`, `C(x, mu)` and `C(x, mu, sigma)`. The shorter ones pass the call on with the defaults filled in: `C(x)` calls `C(x, 0, 1)`, and `C(x, mu)` calls `C(x, mu, 1)`.

There is no method for "`sigma` but not `mu`", because arguments can be left out only from the right. To set `sigma` you have to give `mu` as well, even when you want its default:

```julia
C(1, 0, 2.7)                   # 0.20174523208589615
```

With a semicolon, as in `a_normal`, there is only one method, and you can set either argument by its name.

### Reusing the name of a function

In a note, the chapter says that you can "define a function `sc = sin ∘ cos`" and then call `sc(pi/4)`. That works, but `sc` is a variable whose value is a function, not a named function (see [Generic and anonymous functions](#Generic-and-anonymous-functions)). The difference shows when you use the name again. First the variable:

```julia
sc = sin ∘ cos
sc(pi/4)                       # 0.6496369390800625
sc = 10                        # accepted without a warning
sc(pi/4)                       # ERROR: MethodError: objects of type Int64 are not callable.
sc(x) = (sin ∘ cos)(x)         # ERROR: cannot define function sc; it already has a value
```

The composed function is gone, but the name stays behind like a bone in your throat: `sc` is a variable now, and until you restart `Julia` you can't use it for a named function. That is one reason I don't like the variable option. Now a named function:

```julia
sin_cos(x) = (sin ∘ cos)(x)
sin_cos = 10                   # ERROR: invalid assignment to constant Main.sin_cos. This redefinition may be permitted using the `const` keyword.
sin_cos(pi/4)                  # 0.6496369390800625
```

The function is protected, and it still works. Only the error message is disconcerting, because nobody wrote `const`. But when you define a named function, `Julia` makes its name a constant. The hint about `const` is not a way to keep your function; it tells you how to replace it on purpose.

#### What does `const` do to the function?

It doesn't change the function. It only makes the name refer to something else. To see that the function still exists, give it a second name first, and also define another function that uses it:

```julia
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
