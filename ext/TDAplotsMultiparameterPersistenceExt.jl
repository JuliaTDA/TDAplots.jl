module TDAplotsMultiparameterPersistenceExt

using MultiparameterPersistence: Bifiltration, MulticriticalBifiltration, simplicial_cut
using Makie: Axis, Axis3
import TDAplots: simplicial_plot, simplicial_plot!

const Bifiltrations = Union{Bifiltration,MulticriticalBifiltration}

simplicial_plot(F::Bifiltrations, positions; grade, kwargs...) =
    simplicial_plot(simplicial_cut(F, grade), positions; kwargs...)

simplicial_plot!(ax::Union{Axis,Axis3}, F::Bifiltrations, positions; grade, kwargs...) =
    simplicial_plot!(ax, simplicial_cut(F, grade), positions; kwargs...)

end
