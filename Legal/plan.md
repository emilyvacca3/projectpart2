#### Week 4 Idea:

Calculate the loss in accuracy in the form of € (or joules) it costs to charge the error (remember that the error e is the minimum error where we know that | yhat - y | < e, so the error must be greater than the maximum amount we can be wrong. In this case it can be calculated as c_max - c_min)


#### Week 3

> Emily

1. Get Data From API/Hightmap and combine the maps (lat+lon+hight) independently from bus data.
2. Visualise 3d height map of eindhoven.

> Casper

1. Link bus data to API data (Relies on emily .1)
2. Clean data (finding solutions for non-exact matches, identifying unrealistic spikes/cleaning them) (easier with Ginas .1 or .2)

> Ginas

`Using an assumed hightmap of +0.01m/s until API is done:`

1. visualise 3d bus route, matching 3d map style
2. Visualise 3D bus hight map

#### Week 2

Fine-tune bus stop finder by identifying if the largest distance is 2\*next largest distance, then based set a point between the 2 points with the largest stop distance, then set the distance to either 0.5 \*max distance if maxDistance > nextDistance else nextDistance

Add a "Turn" identifier. Identify when the bus slows down and speeds up in a different direction.

> Casper

- Create a bus stop mapping, including: v/
  - When the bus is at the stop x
  - If the bus stopped at the stop x
  - If a bus stop is due to traffic or a planned stop x
- Reorganize and update file structure with fitting names and camel case.

> Ginas

- Create Bus Route Identification:
  - Indiciate the direction of the bus (Combined with time relativety?)
    - Optional Ideas:
    - Indicate the relative time of the bus (early to late; color mapping?)
    - Incorporate multiple lines over the same road (dotted with color mapping?)

> Emily

- Start on introduction and research surrounding subquestions:
  - Find a research path or direction for research questions
  - Finish a first draft for non-research parts.

#### Week 1

Casper->
	Create plan.md, readme.md, and structure.md structures.
	Create cooperation contract and futher work out file structure.
	Create a "Aquired Knowledge folder and structure."

Emily ->
	Work out report structure (fist draft)
	Summarize assesment form and kick-off and define the goal of the project
	Define research goals.

Ginas ->
	Identify data columns
	learn mapping toolbox
	Perform the "Use the GPS data" objective from the kick-off slides

All -> Think of learning goals
	One Hard and one Soft Skill /
		Hard skill == Matlab, Latex, Data Cleaning, etc.
		Soft == Design, organisation, process, etc.

Idea:
	Hightmap: Use color to indicate energy use/m
	Use opacity to indicate efficiency% (rendiment).
