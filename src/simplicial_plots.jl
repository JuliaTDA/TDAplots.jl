_coordinate(positions, v) = positions[v]
_coordinate(positions::AbstractMatrix, v) = view(positions, :, v)

_first_coordinate(positions) = first(values(positions))
_first_coordinate(positions::AbstractMatrix) = first(eachcol(positions))

function _plot_dimension(positions)
    isempty(positions) && throw(ArgumentError("supply at least one position to set the plot dimension"))
    n = length(_first_coordinate(positions))
    n in (2, 3) || throw(ArgumentError("supply coordinates in two or three dimensions"))
    return n
end

"""
    simplicial_plot(complex, positions; axis=(;), figure=(;), kwargs...)
    simplicial_plot(F::Bifiltration, positions; grade=(scale, level), kwargs...)

Draw a simplicial complex on a new Makie figure. Supply points in label order,
a matrix with points in columns, or a dictionary keyed by vertex label. Two
coordinates select an `Axis` and three select an `Axis3`. The supplied geometry
may be a projection or layout of an abstract complex.

The complex can be a Mapper result, a simplicial nerve, the result of
`MetricSpaces.nerve_2d`, or a flat vector of simplex tuples. Loading
MultiparameterPersistence adds methods for cuts of both kinds of bifiltration.
See [`simplicial_plot!`](@ref) for the layer and highlighting options.
"""
function simplicial_plot(complex, positions; axis=(;), figure=(;), kwargs...)
    n = _plot_dimension(positions)
    f = Figure(; figure...)
    ax = if n == 2
        Axis(f[1, 1]; merge((aspect=DataAspect(),), axis)...)
    else
        Axis3(f[1, 1]; merge((aspect=:data,), axis)...)
    end
    simplicial_plot!(ax, complex, positions; kwargs...)
    hidedecorations!(ax)
    hidespines!(ax)
    return f
end

"""
    simplicial_plot!(ax, complex, positions; dimensions=(0, 1, 2, 3),
        highlight=(), star=nothing, vertex_labels=false, ...)

Add selected dimensions to an existing `Axis` or `Axis3` and return the axis.
Use `highlight` with vertex-label pairs for a cycle or chain, and `star=v` to
emphasize the closed star of vertex `v` in the visible skeleton. In three
dimensions, tetrahedra use a separate surface color on their exposed faces.
To draw a 2D projection of a complex with tetrahedra, use
`dimensions=(0, 1, 2)`. Higher-dimensional simplices can be explored via
their skeleton.

Colors and sizes can be set with `vertex_color`, `edge_color`, `face_color`,
`tetrahedron_color`, `highlight_color`, `markersize` and `linewidth`.
"""
function simplicial_plot!(ax::Union{Axis,Axis3}, complex, positions; dimensions=(0, 1, 2, 3),
        highlight=(), star=nothing, vertex_labels=false, vertex_color="#252545",
        edge_color="#545777", face_color=("#7766b4", 0.32), tetrahedron_color="#36a697",
        highlight_color="#c25d21", markersize=8, linewidth=1.45)
    all(d -> d in 0:3, dimensions) ||
        throw(ArgumentError("display dimensions must be between 0 and 3"))
    n = _plot_dimension(positions)
    (ax isa Axis ? 2 : 3) == n ||
        throw(ArgumentError("position dimension must match the axis"))
    vertices = Int[only(s) for s in simplices(complex, 0)]
    layers = ntuple(d -> d in dimensions ? collect(simplices(complex, d)) : (), 3)
    edges, triangles, tetrahedra = layers
    n == 2 && !isempty(tetrahedra) &&
        throw(ArgumentError("tetrahedra require Axis3; use dimensions=(0, 1, 2) for a projection"))

    points = Dict{Int,Point{n,Float64}}()
    for v in vertices
        p = _coordinate(positions, v)
        length(p) == n && all(isfinite, p) ||
            throw(ArgumentError("vertex $v needs $n finite coordinates"))
        points[v] = Point{n,Float64}(Tuple(p))
    end
    !isnothing(star) && !haskey(points, star) &&
        throw(ArgumentError("the selected vertex $star is absent from the complex"))

    # Highlight only supplied simplices. A three-cycle can bound a face or
    # remain a hole, even when its three edges have identical coordinates.
    chain = Set(minmax(a, b) for (a, b) in highlight)
    if !isempty(chain)
        actual = Set(minmax(a, b) for (a, b) in simplices(complex, 1))
        issubset(chain, actual) || throw(ArgumentError("highlight contains an absent edge"))
    end
    star_cells = _displayed_star(layers, star)
    in_star(s) = !isempty(star_cells) && _ordered_vertices(s) in star_cells
    facets = Dict{NTuple{3,Int},Int}()
    for tet in tetrahedra, k in eachindex(tet)
        face = _ordered_vertices(ntuple(i -> tet[i < k ? i : i + 1], 3))
        facets[face] = get(facets, face, 0) + 1
    end
    exposed_triangles = isempty(facets) ? triangles :
        (s for s in triangles if !haskey(facets, _ordered_vertices(s)))
    star_faces, other_faces = _split_simplices(in_star, exposed_triangles)
    _draw_simplicial_faces!(ax, points, other_faces, face_color)
    _draw_simplicial_faces!(ax, points, star_faces, (highlight_color, 0.35))
    if !isempty(tetrahedra)
        exterior = sort!([f for (f, count) in facets if count == 1])
        selected, other = _split_simplices(in_star, exterior)
        _draw_simplicial_faces!(ax, points, other, tetrahedron_color)
        _draw_simplicial_faces!(ax, points, selected, highlight_color)
    end
    emphasized, ordinary = _split_simplices(
        s -> minmax(s...) in chain || in_star(s), edges)
    _draw_simplicial_edges!(ax, points, ordinary, edge_color, linewidth)
    _draw_simplicial_edges!(ax, points, emphasized, highlight_color, 2.4linewidth)

    if 0 in dimensions && !isempty(vertices)
        ps = [points[v] for v in vertices]
        scatter!(ax, ps; color=vertex_color, markersize)
        isnothing(star) ||
            scatter!(ax, [points[star]]; color=highlight_color, markersize=1.35markersize)
        vertex_labels && text!(ax, ps; text=string.(vertices), offset=(8, 6),
            color=vertex_color, fontsize=12)
    end
    return ax
end

simplicial_plot!(ax::Union{Axis,Axis3}, M::AbstractMapper, positions; kwargs...) =
    simplicial_plot!(ax, M.g, positions; kwargs...)

_ordered_vertices(s) = issorted(s) ? s : Tuple(sort!(collect(s)))

function _displayed_star(layers, vertex)
    star = Set{Tuple{Vararg{Int}}}()
    isnothing(vertex) && return star
    for layer in layers, s in layer
        vertex in s || continue
        ordered = _ordered_vertices(s)
        for mask in 1:((1 << length(ordered)) - 1)
            push!(star, Tuple(v for (i, v) in enumerate(ordered) if !iszero(mask & (1 << (i - 1)))))
        end
    end
    return star
end

function _split_simplices(predicate, layer)
    matches = Tuple[]
    rest = Tuple[]
    for s in layer
        push!(predicate(s) ? matches : rest, s)
    end
    return matches, rest
end

function _draw_simplicial_faces!(ax, points, faces, color)
    isempty(faces) && return
    ps = [points[v] for face in faces for v in face]
    indices = [Makie.GLTriangleFace(i, i + 1, i + 2) for i in 1:3:length(ps)]
    mesh!(ax, ps, indices; color, shading=Makie.NoShading)
end

function _draw_simplicial_edges!(ax, points, edges, color, linewidth)
    isempty(edges) && return
    linesegments!(ax, [points[v] for edge in edges for v in edge]; color, linewidth)
end
