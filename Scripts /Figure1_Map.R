##### Figure 1 - Puerto Rico Map  #######
# Carolina Melendez Declet
# cvmd@hawaii.edu
# 11/30/2026
# This script is to plot a satellite map of La Parguera showing our chemistry sampling sties with a map of Puerto Rico 

###### Load Libraries #####
library(tidyverse)
library(here)
library(sf)
library(tidyterra)
library(maptiles)
library(ggspatial)
library(patchwork)

##### Load Data #####
UlvaFieldData <- read_csv(here("Data","Base de datos_cphr.csv"),
                          locale = locale(encoding = "Latin1")) |> # Ask Mica about this 
  mutate(DateTime = mdy_hm(paste(Date, Time)),
         Date_Fixed = mdy(Date)) |> 
  filter(Site_ID == "Collado" |
           Site_ID == "Atravesado" |
           Site_ID == "San Cristobal" |
           Site_ID == "El Palo" |
           Site_ID == "Laurel") |>  # This dataset had other reef sites that I will be not be using, so I filted the ones I need 
  filter(Date_Fixed >= as.Date("2025-01-01") & 
           Date_Fixed < as.Date("2025-12-31"))

###### Create a Separate Dataframe ######
# Creating a separate dataframe just for mapping the chem sites 

ChemSites <- UlvaFieldData |> 
  distinct(Site_ID, Latitude, Longitude) |> # We can use distinct () to tell R to keep certain columns of our data 
  drop_na ()

Wayback <- create_provider(
  name = "Esri.Wayback2025",
  url = "https://wayback.maptiles.arcgis.com/arcgis/rest/services/World_Imagery/WMTS/1.0.0/default028mm/MapServer/tile/25285/{z}/{y}/{x}.jpg",
 citation = "Esri World Imagery Wayback (2025-05-29)"
)


###### Define Area of Interest ##### 
# Step 1: convert your data frame to an sf object
ChemSites_sf <- st_as_sf(ChemSites,
                         coords = c("Longitude", "Latitude"),
                         crs = 4326)
# coords tells sf which columns hold longitude and latitude

# Step 2: get the bounding box and add a small buffer
# the + c(...) pads all four sides by ~0.4 km so points aren't at the edge
bbox_chem <- st_bbox(ChemSites_sf) + c(-0.010, -0.006, 0.010, 0.012)

# Step 3: download tiles for that extent
Map_satellite <- get_tiles(
  st_as_sfc(bbox_chem), # the area to download
  provider = Wayback, # which tile source to use
  zoom = 14, # level of detail (3 = continent, 20 = building)
  crop = TRUE,  # clip to our exact bbox (vs. slightly larger)
  cachedir = here("Data", "tiles_cache")) # save tiles to disk

# Step 4: Test if it worked 
ggplot() +
  geom_spatraster_rgb(data = Map_satellite) +
  coord_sf(crs = 4326) +
  theme_minimal()

###### Reef Site Map ######
pal <- c("Atravesado" = "#9E0142",
         "El Palo" = "#C51B7D",
         "Laurel" = "#DE77AE",
         "San Cristobal" = "#F1B6DA",
         "Collado" = "#4d9221")

pal_outline <- c("Atravesado" = "#D94D80",
                 "El Palo" = "#E968AC",
                 "Laurel" = "#F0ABD0",
                 "San Cristobal" = "#FCE2F0",
                 "Collado" = "#91C65A")


ChemMap <- ggplot () +
  geom_spatraster_rgb(data = Map_satellite) +
  geom_point(data = ChemSites, aes(x= Longitude, y= Latitude, fill = Site_ID, color = Site_ID),
             size = 4, shape = 21) + 
  # We can use "shape = 21" because it has both a border and a fill color, and it can be customized 
  geom_text(data = ChemSites,
            aes(x = Longitude, y = Latitude, label= Site_ID),
            size = 4, color = "white", vjust = 2) +
  scale_fill_manual(values=pal) +
  annotation_north_arrow(location = "tl") + # north arrow
  annotation_scale(           # scale bar
    location = "bl",          # bl = bottom-left
    bar_cols = c("#252525", "white")) + # colors for the scale bar, the dark greyish is from colourbrewer 
  scale_color_manual(values = pal_outline) +
  coord_sf(crs = 4326) +
  theme_minimal() +
  theme(legend.position = "none")
        #panel.border = element_rect(colour = "red", fill=NA, linewidth=1)) # adding a red line around the plot 

ChemMap

###### Puerto Rico Map ######

## Step 1: Define Area of Interest

# xmin/xmax = westmost/eastmost longitude
# ymin/ymax = southernmost/northernmost latitude

puertorico_bbox <- st_as_sfc(
  st_bbox(c(xmin = -67.35, ymin = 17.80, # includes Vieques y Culebra 
            xmax = -65.20, ymax = 18.60), 
          crs = 4326) # crs = 4326 means WGS84 — the lat/lon system your GPS uses
)

## Download the Tiles 

Map_satellite_PR <- get_tiles(
  puertorico_bbox, # the area to download
  provider = Wayback, # which tile source to use
  zoom = 10, # level of detail (3 = continent, 20 = building)
  crop = TRUE,  # clip to our exact bbox (vs. slightly larger)
  cachedir = here("Data", "tiles_cache")) # save tiles to disk

## Testing Puerto Rico Map
PRMap <- ggplot() +
  geom_spatraster_rgb(data = Map_satellite_PR) +
  geom_rect(aes(xmin = -67.100, xmax = -67.060, ymin = 17.924, ymax = 17.967),color = "red", fill = NA) + # adding a box around the La Parguera area, got these coordinates from google 
  coord_sf(crs = 4326) +
  theme_minimal()

PRMap

# PR te amooooo <3 

##### Final Map #####
## Prepping Puerto Rico Map 
PRMap_inset <- PRMap +
  theme_void() + # removes all axis from the plot 
  theme(
    plot.background = element_rect(fill = "transparent", color = NA),
    panel.background = element_rect(fill = "transparent", color = NA),
    panel.border = element_rect(color = "white", fill = NA, linewidth = 1))
PRMap_inset

# Final Map 
FinalMap <- ChemMap + 
  inset_element( # we can insert a plot using "inset_element()" in patchwork 
    PRMap_inset,
    left = 0.63, # had to play around until I got the right area 
    bottom = 0.79,
    right = 0.94,
    top = 0.93
  )

FinalMap

# https://www.youtube.com/watch?v=C5Ik-WkPuGQ&t=112s

##### Saving Patchwork Plot #####
ggsave(
  here("Outputs", "Figure1_ReefSitesMap.png"),
  plot = FinalMap,
  width = 12,
  height = 7,
  dpi = 300
)
