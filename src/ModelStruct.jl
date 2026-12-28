#defining the ambiguity model Properties
Base.@kwdef mutable struct AmbiguityModelProps
    rep::Matrix{Vector{Float64}} =Matrix{Vector{Float64}}(undef, N, N) #matrix of priors about reputation of agent j according to agent i 
    p_error::Float64 = 0.02
    p_observe::Float64 = 0.9 #probability of updating truthfully a prior
    p_misperception::Float64 = 0.05 #probability of updatini wrongly a prior (misperception)
    max_priors::Int64 = 5 #max number of priors stored by each agent
    p_mutation::Float64 = 0.001#probability of having a random mutation
    p_evolve::Float64 = 0.001 #percentage of population that can change kind at each step
    n_evolve::Int64 = 50 #evolution happens every n steps
    n_played_log::Dict{Int, Vector{Int}} = Dict(id => Int[] for id in 1:25)
    comparison_n_played_log::Vector{Tuple{Int,Int}} = Tuple{Int,Int}[]
    coop_window::Int64 = 50
    coop_window_count::Int64 = 0
    coop_window_log::Vector{Float64} = Float64[]
    b::Float64 = 5.0 #benefit of received cooperation
    c::Float64 = 1.0 #cost of giving cooperation
end

#defining the NoisyInfo model Properties
Base.@kwdef mutable struct NoisyInfoModelProps
    rep::Matrix{Symbol} =  Matrix{Symbol}(undef, N, N) #matrix of subjective reputation of agent j according to agent i 
    p_error::Float64 = 0.02
    p_observe::Float64 = 0.9
    p_misperception::Float64 = 0.05
    p_noise::Float64 = 0.02
    p_mutation::Float64 = 0.001
    p_evolve::Float64 = 0.001 #percentage of population that can change kind at each step
    n_evolve::Int64 = 50 #evolution happens every n steps
    n_played_log::Dict{Int, Vector{Int}} =  Dict(id => Int[] for id in 1:25)
    comparison_n_played_log::Vector{Tuple{Int,Int}} = Tuple{Int,Int}[]
    coop_window::Int64 = 50
    coop_window_count::Int64 = 0
    coop_window_log::Vector{Float64} = Float64[]
    b::Float64 = 5.0 #benefit of received cooperation
    c::Float64 = 1.0 #cost of giving cooperation
end


#defining the PerfectInfo model Properties
mutable struct ModelProps
    θ::Vector{Symbol} #objective reputation according to Stern Judging
    p_error::Float64
    p_mutation::Float64
    p_evolve::Float64 #percentage of population that can change kind at each step
    n_evolve::Int64 #evolution happens every n steps
    n_played_log::Dict{Int, Vector{Int}}
    comparison_n_played_log::Vector{Tuple{Int,Int}}
    coop_window::Int64
    coop_window_count::Int64
    coop_window_log::Vector{Float64}
    b::Float64 #benefit of received cooperation
    c::Float64 #cost of giving cooperation
end
#Filling the model properties (defining parameters)
properties = ModelProps(
    Vector{Symbol}(undef, N),
   0.02, 0.001, 0.001, 50, Dict(id => Int[] for id in 1:25), Tuple{Int,Int}[], 50, 0, Float64[], 5.0, 1.0
)
