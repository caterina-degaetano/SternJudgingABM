
include("N_GiftGame.jl")
include("SharedFunctions.jl")
include("Noise.jl")


function noisy_model_step!(model)

for ag in allagents(model) #previous rounds cooperation doesn't count
        ag.C_given = 0
        ag.C_received = 0
        ag.strategy = :D
    end

# random donor
donor=rand(abmrng(model), allagents(model))

#random recipient forced to be different from the donor
all = collect(allagents(model))
recipient = rand(abmrng(model), all)
    while recipient.id == donor.id
        recipient = rand(abmrng(model), all)
    end
#one round of gift game per step
noisy_interact!(donor, recipient, model)

#tracking cooperation
if donor.strategy == :C
    model.coop_window_count += 1
end

if abmtime(model) % model.coop_window == 0
    push!(model.coop_window_log, model.coop_window_count / model.coop_window)
    model.coop_window_count = 0
end

#reputation update at the subjective level with noise/misperception

for observer in allagents(model)
 noisy_update!(observer, donor, recipient, model)
end

#payoff computation

payoff!(donor, model)
payoff!(recipient, model)
 
#update of the times an agent has played
donor.n_played+=1
recipient.n_played+=1

#update of the average payoff of the playing agents
av_payoff!(donor)
av_payoff!(recipient)
#the evolution dynamic

all = collect(allagents(model))
#evolution happens every n steps
 
#only a percentage of agents evolve
  evolving = rand(abmrng(model), all, max(1, round(Int, model.p_evolve * length(all))))
    for ag in evolving
       evolution_step!(ag, model)
    end
end

include("DataFunctions.jl")

function run_noisy_info(steps, label; kwargs...)
#defining the model
Noisy_properties = NoisyInfoModelProps(; kwargs...)
model = StandardABM(Agent; properties=Noisy_properties, scheduler=Schedulers.Randomly(),  model_step! = noisy_model_step!)
#populating the model
for i in 1:N
    kind = :COND 
    add_agent!(model; kind=kind, C_given=0, C_received=0, n_played=0, payoff=0.0, av_payoff= 0.0, strategy=:C)
end
#filling reputation parameters
model.rep = [:G for _ in 1:N, _ in 1:N] 
#model.rep = [[1.0] for _ in 1:N, _ in 1:N]
#finally run the model!
_, data_model = run!(model, steps;
   mdata = [pct_ALLC, pct_ALLD, pct_COND, coop_rate,
             mean_payoff_ALLC, mean_payoff_ALLD, mean_payoff_COND]
)


#and access the data
#final_ALLC = mean(data_model.pct_ALLC[end-999:end])
#final_ALLD = mean(data_model.pct_ALLD[end-999:end])
#final_COND = mean(data_model.pct_COND[end-999:end])
#final_coop = mean(data_model.pct_cooperation[end-999:end])

#and plot the dynamics

# cooperation over time
#p1 = plot(model.coop_window_log,
   # title = "Cooperation rate over time (windowed, NOISY INFO)",
    #xlabel = "block (each = $(Noisy_properties.coop_window) steps)",
    #ylabel = "cooperation rate")

# kinds over time
#p2 = plot(data_model.pct_ALLC, label="Unconditional Cooperators")
#plot!(p2, data_model.pct_ALLD, label="Unconditional Defectors")
#plot!(p2, data_model.pct_COND, label="Stern Judging", title="Population composition over time(NOISY INFO)")

# payoff by kind at final step (helpful to assess parameters)
#p3 = plot(data_model.mean_payoff_ALLC, label="ALLC payoff")
#plot!(p3, data_model.mean_payoff_ALLD, label="ALLD payoff")
#plot!(p3, data_model.mean_payoff_COND, label="COND payoff", 
      #title="Mean payoff by strategy over time(NOISY INFO)")
#save data

#savefig(p1, "outputs/Cooperation(NOISY)_$(label).png")
#savefig(p2, "outputs/Population(NOISY)_$(label).png")
#savefig(p3, "outputs/Payoff(NOISY)_$(label).png")
#summary_data = DataFrame(
   # av_final_ALLC = [final_ALLC],
   # av_final_ALLD = [final_ALLD],
   # av_final_COND = [final_COND],
   # av_final_coop = [final_coop]
#)
#CSV.write("outputs/noisy_summary_$(label).csv", summary_data)
return data_model
end

function sweep_noisy_info(θ::Symbol, values; steps = 10e4)
     results = Vector{DataFrame}()

  for i in values
    data_model = run_noisy_info(steps, "sweep_$(θ)_$(i)" ; Dict(θ => i)...)
    data_model[!, :parameter_value] .= i
    data_model[!, :parameter_name]  .= string(θ)
    push!(results, data_model)
  end

  p1 = plot(title= "percentage of ALLC overtime")
  p2 = plot(title= "percentage of ALLC overtime")
  p3 = plot(title= "percentage of ALLC overtime")

  for (idx, dm) in enumerate(results)
     plot!(p1, dm.step, dm.pct_ALLC, label="$(θ)=$(b)" )
  end

  for (idx, dm) in enumerate(results)
     plot!(p2, dm.step, dm.pct_ALLD, label="$(θ)=$(b)" )
  end

 for (idx, dm) in enumerate(results)
     plot!(p3, dm.step, dm.pct_COND, label="$(θ)=$(b)" )
  end
  
  display(p1, p2, p3)
end
