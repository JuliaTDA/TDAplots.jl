using Documenter
using TDAplots
using ToMATo

DocMeta.setdocmeta!(TDAplots, :DocTestSetup, :(using TDAplots); recursive = true)

include("site.jl")

repo = "github.com/JuliaTDA/TDAplots.jl"
branch = "main"
publish = get(ENV, "JULIATDA_DOCS_DEPLOY", "false") == "true"
previews = false
format = julia_tda_format(repo, branch, "Plot persistence and density modes, and use linked Mapper views to trace a graph back to your data."; publish, previews)

makedocs(;
    root=@__DIR__,
    modules = [TDAplots],
    sitename = "TDAplots.jl",
    authors = "G. Vituri and contributors",
    # `using TDAplots` re-exports TDAmapper/MetricSpaces, and several docstrings
    # cross-reference symbols documented in those packages' own sites. Skip
    # doctesting, do not require every re-exported symbol to appear here, and
    # demote unresolved cross-references to warnings so the site still renders.
    doctest = false,
    checkdocs = :none,
    warnonly = [:cross_references, :docs_block],
    format,
    pages = [
        "Home" => "index.md",
        "Does this crossing connect?" => "examples/crossing.md",
        "Mapper tutorial" => "mapper.md",
        "Layouts and interpretation" => "layouts.md",
        "Simplicial complexes" => "simplicial.md",
        "Persistence and ToMATo" => "persistence.md",
        "Practical guide" => "practical.md",
        "API reference" => "api.md",
    ],
)

build = joinpath(@__DIR__, "build")
finish_julia_tda_docs(build)

if format.deploy_decision.all_ok
    DocumenterVitepress.deploydocs(; root=@__DIR__, repo, target=build, devbranch=branch, push_preview=previews)
end
