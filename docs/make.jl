CI = get(ENV, "CI", nothing) == "true" || get(ENV, "GITHUB_TOKEN", nothing) !== nothing
using Documenter, Dates
using Calculus
# Bring the CalculusWithJuliaSquared module binding into scope so its docstrings can be
# pulled into an API section here. It ships with the package (Calculus reexports it), so
# this embeds CWJS's API reference natively in the Calculus site — no cross-repo HTML.
using Calculus.CalculusWithJuliaSquared

@info "Building Documentation"
makedocs(;
    modules=[Calculus, CalculusWithJuliaSquared],
    sitename = "Calculus",
    pagesonly = true,
    # No doctests here: the only ones are CWJS's docstring examples, and each starts with
    # `using CalculusWithJuliaSquared`, which this env cannot load by name (CWJS comes in
    # through Calculus) -- they failed on every build. CWJS's own test suite runs them.
    # To re-enable (planned when chapter 2's docs are revisited), first add CWJS as a
    # direct dependency of docs/Project.toml.
    doctest = false,
    # CWJS is installed as an extracted package tree (no .git), so Documenter can't infer a
    # remote for its docstrings' "source" links. Point them at the fork's main branch.
    remotes = Dict(
        pkgdir(CalculusWithJuliaSquared) =>
            (Documenter.Remotes.GitHub("FourMInfo", "CalculusWithJuliaSquared.jl"), "main"),
    ),
    pages = [
        "index.md",
        "API/CalculusWithJuliaSquared.md",
        "Differential Calculus" => [
            "Differential_Calculus/01 Derivatives and Rules.md",
            "Differential_Calculus/02 Applications and Extrema.md",
            "Differential_Calculus/03 Curve Sketching.md",
        ],
        "Integral Calculus" => [
            "Integral_Calculus/01 Definite Integral.md",
            "Integral_Calculus/02 Antiderivatives and Main Theorem.md",
            "Integral_Calculus/03 Integration Techniques.md",
        ],
        "Commentary on CWJSN" => [
            "Mathematical Basics" => [
                "Commentary_on_CWJSN/01 From Calculator to Computer.md",
                "Commentary_on_CWJSN/02 Variables.md",
                "Commentary_on_CWJSN/03 Number Systems.md",
                "Commentary_on_CWJSN/04 Inequalities and Logical Expressions.md",
                "Commentary_on_CWJSN/05-1 Vectors and Containers.md",
                "Commentary_on_CWJSN/05-2 The Container Interface.md",
                "Commentary_on_CWJSN/06 Ranges and Sets.md",
            ],
            "Precalculus" => [
                "Commentary_on_CWJSN/07-1 Functions.md",
                "Commentary_on_CWJSN/07-2 Functions Questions.md",
            ],
        ],
        "sites.md",
    ],
    format = Documenter.HTML(
        prettyurls = CI,
        # Top-level sidebar sections close like the nested commentary groups (Aron 2026-12-15).
        collapselevel = 1,
        edit_link = "main",
        assets = ["assets/custom.css"],
        inventory_version = "0.1.0",
        mathengine = Documenter.MathJax3(Dict(
            :loader => Dict("load" => ["[tex]/physics", "[tex]/ams"]),
            :tex => Dict(
                "packages" => ["base", "ams", "mathtools"],
                "inlineMath" => [["\$", "\$"]],
                "displayMath" => [["\$\$", "\$\$"], ["\\[", "\\]"]],
            ),
        )),
        footer = "Powered by [Documenter.jl](https://documenter.jl) and the [Julia Programming Language](https://julialang.org) generated on $(Dates.format(Dates.now(), "yyyy-mm-dd HH:MM:ss"))"
    ),
)

@info "Deploying Documentation"
if CI
    # Override to target math_tech_study for cross-repository deployment
    # DO NOT REMOVE OR CHANGE THIS
    ENV["GITHUB_REPOSITORY"] = "FourMInfo/math_tech_study"
    deploydocs(
        repo = "github.com/FourMInfo/math_tech_study.git",
        target = "build",
        push_preview = true,
        devbranch = "main",
        dirname = "calculus",
    )
end

@info "Finished with Documentation"
