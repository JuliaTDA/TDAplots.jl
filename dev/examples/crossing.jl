using CairoMakie, TDAplots
using Graphs: connected_components

# Two straight strands are separated in height and cross in the xy projection.
t = range(-1.0, 1.0; length=41)
strands = vcat([[u, 0.65u, 0.8] for u in t],
               [[u, -0.65u, -0.8] for u in t])
X = EuclideanSpace(strands)
landmarks = vcat(collect(1:10:41), collect(42:10:82))
M = ball_mapper(X, landmarks, 0.41)
z = last.(X)
heights = node_colors(M, z)
positions = layout_generic(M, centers -> centers[[1, 3], :])

@assert length(connected_components(M.g)) == 2
@assert sort(unique(vcat(M.C...))) == collect(eachindex(X))
@assert all(ids -> all(>(0), z[ids]) || all(<(0), z[ids]), M.C)

# Highlight the node centred at the crossing on the upper strand.
upper_nodes = findall(>(0), heights)
selected = upper_nodes[argmin([abs(positions[i][1]) for i in upper_nodes])]

function crossing_figure()
    with_theme(Theme(size=(960, 470), backgroundcolor="#f8f3fc",
                    Axis=(backgroundcolor="#fcf9ff", titlesize=20,
                          xautolimitmargin=(0.15, 0.15), yautolimitmargin=(0.13, 0.13)))) do
        result = mapper_explorer(M; layout_function=_ -> positions, dims=[1, 2],
                                 node_values=heights, node_size=fill(25, length(M.C)),
                                 colormap=["#ae5b34", "#437b73"], edge_size=2, markersize=8)
        result.selected_node[] = selected
        figure = result.figure
        colorbar = only(contents(figure[1, 2]))
        colorbar.label = "Mean member height"
        colorbar.ticks = [-0.8, 0.8]
        Label(figure[0, 1:3], "Does this crossing connect?";
              halign=:left, fontsize=30, font=:bold, color="#231734")
        Label(figure[2, 1], "Centroid positions use x and z";
              fontsize=15, color="#514660")
        Label(figure[2, 3], "Observations use x and y";
              fontsize=15, color="#514660")
        result
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    output = isempty(ARGS) ? "crossing.png" : only(ARGS)
    save(output, crossing_figure().figure)
end
