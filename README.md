# Weather Activity Planner

We built Weather Activity Planner for our CPSC 411 class at California State University, Fullerton. The app helps people plan activities around the weather. Users can check forecasts, save their favorite cities, and organize upcoming plans in one place.

We used Swift and SwiftUI to build the app, Open-Meteo for weather and city search, and SwiftData to save information on the device.

## Features

- **Home:** Check today's weather and upcoming activities. Refresh the weather and see when it was last updated.
- **Forecast:** View current conditions, the next 24 hours, and the seven-day forecast. Compare precipitation chances or tap a date for details and activity suggestions.
- **City Search:** Search for a city or explore suggested locations. View its weather or set it as your home city.
- **Favorites:** Save cities and see their current weather, local time, and time zone. Remove them whenever needed.
- **Plans:** Add, edit, or delete activities. Each plan can have a date, location, indoor/outdoor setting, and notes. Plans can also be created from the daily forecast.
- **RSVPs:** Add friends to a plan and keep track of who is going, pending, or declined. Responses are entered and saved locally.
- **Settings:** Change the appearance, temperature units, weather backgrounds, auto refresh, and location preferences.

## Screenshots

All screenshots below were captured from the running iPhone simulator in Dark Mode.

### Home and Forecast

| Home | Current & hourly forecast | Seven-day forecast |
|:--:|:--:|:--:|
| <img src="screenshots/home.png" width="260" alt="Home screen with Fullerton weather and upcoming activities"> | <img src="screenshots/forecast-current-hourly.png" width="260" alt="Current weather and the next 24 hours"> | <img src="screenshots/forecast-seven-day.png" width="260" alt="Seven-day forecast listing daily weather"> |

### Day Details and Activity Recommendation

<img src="screenshots/forecast-day-details.png" width="290" alt="Selected forecast day with activity recommendation and plan button">

### City Search and Favorites

| Explore cities | Search results | Select a city | Favorites |
|:--:|:--:|:--:|:--:|
| <img src="screenshots/city-search.png" width="220" alt="City Search screen"> | <img src="screenshots/city-search-results.png" width="220" alt="Results for Brea"> | <img src="screenshots/city-selection.png" width="220" alt="Options to view a city's forecast or set it as home"> | <img src="screenshots/favorites.png" width="220" alt="Favorite city with weather information"> |

### Plans and RSVPs

| Saved plans | Plan details | RSVP overview | Guest responses |
|:--:|:--:|:--:|:--:|
| <img src="screenshots/plans.png" width="220" alt="Plans list"> | <img src="screenshots/plan-details.png" width="220" alt="Plan details with edit and invitation options"> | <img src="screenshots/rsvp-overview.png" width="220" alt="Invitations screen with Going Pending and Declined totals"> | <img src="screenshots/rsvp-guest-list.png" width="220" alt="Individual invitation responses"> |

### Settings

| Appearance and weather | Location and preferences |
|:--:|:--:|
| <img src="screenshots/settings-appearance.png" width="270" alt="Settings appearance and temperature options"> | <img src="screenshots/settings-preferences.png" width="270" alt="Settings location, reset, and application information"> |

## Technology

| Technology | Use |
|---|---|
| Swift | Application logic and data types |
| SwiftUI | Views, navigation, forms, and state-driven interface |
| Swift Charts | Weekly precipitation bar chart |
| Core Location and MapKit | Device location and city lookup |
| Xcode | Building, running, and testing the iOS app |
| Open-Meteo Forecast API | Current, hourly, and daily weather |
| Open-Meteo Geocoding API | Searching cities and their coordinates |
| SwiftData | Locally saving favorite cities, activities, and invitations |
| AppStorage / UserDefaults | Preferences such as appearance, units, and home city |
| XCTest | Automated tests for models and recommendation logic |
| Git and GitHub | Collaboration, commits, branches, and pull requests |

## How It Works

### Weather and city lookup

1. Choose a city or allow the app to use your current location.
2. The Open-Meteo Geocoding API provides the city's coordinates when searching by name.
3. WeatherService.swift uses URLSession to request the weather for those coordinates.
4. JSONDecoder reads the response into the Codable models in WeatherResponse.swift.
5. ForecastViewModel.swift passes the weather data and loading or error messages to the views.
6. When a user plans an activity, ActivityWeatherRecommendation.swift uses the forecast temperature, weather code, and precipitation chance to suggest whether conditions are suitable.

### APIs used

- [Open-Meteo Forecast API](https://open-meteo.com/en/docs): Provides current weather, 24 hourly forecasts, seven daily forecasts, and the city's time zone. Endpoint: https://api.open-meteo.com/v1/forecast
- [Open-Meteo Geocoding API](https://open-meteo.com/en/docs/geocoding-api): Finds up to 10 matching cities and their coordinates. Endpoint: https://geocoding-api.open-meteo.com/v1/search

We use the free non-commercial service for this class project. No API key is needed. Weather data comes from Open-Meteo. See their [API usage limits](https://open-meteo.com/en/pricing).

### Saving user data

We use SwiftData to save three types of records:

- **FavoriteCity:** Stores saved cities and their coordinates.
- **dbActivity:** Stores the name, date, location, indoor/outdoor choice, and notes for an activity.
- **ActivityInvitation:** Stores a friend's name, RSVP status, and the ID of the activity.

These records are available when the app is reopened. Deleting a plan also removes its associated RSVP records. AppStorage saves settings such as temperature units, appearance, weather backgrounds, and auto refresh. The home city is saved as JSON in UserDefaults.

### Navigation and appearance

The five main tabs are Home, Forecast, Search, Favorites, and Plans. We use TabView to switch between them and NavigationStack, NavigationLink, and sheets to open other screens. For example, users can go from Forecast to Day Details, create a plan for that date, and find it again in Plans.

We use @State and @StateObject to manage view state, @Published for weather updates, @Query to read saved records, and @AppStorage for preferences.

The current weather card fades into view, the background changes with the weather, and the favorite button bounces when its saved state changes. The app supports Light Mode, Dark Mode, and the system's Reduce Motion setting.

### Swift data structures and types

| Type | How we used it |
|---|---|
| Array | Stores city search results, daily weather codes, and precipitation percentages. |
| Struct | City and WeatherResponse hold the data returned by the APIs. |
| Class | ForecastViewModel manages weather data; FavoriteCity stores a saved city. |
| Enum | ContentView.Tab identifies which tab is selected. |
| Optional | HourlyWeather? and String? allow for missing forecast or city region data. |

### SwiftUI controls

| Control | How we used it |
|---|---|
| List | Shows search results, favorites, and saved activities. |
| Form | Groups activity fields and settings. |
| TextField | Lets users enter activity names, notes, and city searches. |
| DatePicker | Selects the date and time for an activity. |
| Toggle | Turns options on or off, such as auto refresh or outdoor activities. |
| Picker | Changes appearance, temperature units, and RSVP status. |
| Button | Refreshes weather, saves activities, and selects or removes cities. |
| ScrollView | Lets users scroll through the forecasts. |
| Confirmation dialog | Asks users how to use a selected city or whether to delete a plan. |

## How to Run

1. Install Xcode on a Mac with an iPhone simulator running iOS 26.5 or later. The project's iOS deployment target is 26.5.
2. Clone this repository:

   ```bash
   git clone https://github.com/A05-Z04/411-Project.git
   cd 411-Project
   ```

3. Open the **entire Xcode project**:

   ```bash
   open WeatherActivityPlanner/WeatherActivityPlanner.xcodeproj
   ```

4. Select the WeatherActivityPlanner scheme and an iPhone simulator.
5. Press **Command + B** to build, then **Command + R** to run.
6. Optionally allow location access; city search can be used without it.

An internet connection is needed for fresh API weather and city search results. No personal API key is required for the Open-Meteo endpoints used by this project.

## Testing

We included tests for decoding weather data, interpreting weather codes, activity recommendations, and the activity model. During development we also checked navigation, forecasts, city search, favorites, saved plans, RSVPs, and settings in the simulator.

Press **Command + U** in Xcode to run the tests.

## Known Limitations

- Weather forecasts are limited to the available forecast dates.
- Weather updates and city searches need an internet connection.
- Saved cities, plans, and RSVP responses stay on the device. They do not sync between devices.
- RSVP responses are entered manually. The app does not send invitations or notifications.
- Activity recommendations use simple weather rules.

## Challenges and What We Learned

One challenge was loading weather from the API without getting the screens stuck while waiting for a response. We also had to handle missing weather data, format dates for different cities, and pass forecast information into the activity form.

Since we worked on separate branches, we had to coordinate our changes and fix issues when connecting the screens. This project helped us get more comfortable with SwiftUI, API requests, SwiftData, and working together using Git.

## Extra Credit: Weekly Precipitation Chart

We used Swift Charts to display the highest hourly chance of precipitation for each of the next seven days. PrecipitationChartView.swift pairs the dates with the precipitation_probability_max values from Open-Meteo. The graph ranges from 0% to 100% and uses teal for the lowest chances, including tied days. The weather icons also help users compare days before making outdoor plans.

<img src="screenshots/weekly-precipitation.png" width="260" alt="Weekly Precipitation Chart">

In the iPhone simulator, we verified that all seven percentages and weather icons matched the forecast list for Santa Ana.

## Team

- **Sahil Modi:**
  - Built the Home screen and tab navigation, including the refresh button, pull-to-refresh, and last updated time.
  - Added the option to preview a city's weather or save it as the home city.
  - Expanded the forecast with daily details, hourly cards, local forecast times, and day/night icons.
  - Improved search with suggested cities, and added current weather, local time, and removal controls to Favorites.
  - Worked on Settings, temperature units, auto refresh, saved preferences, and location permissions.
  - Added weather backgrounds, appearance options, and animations with Reduce Motion support.
  - Built and tested the weekly precipitation chart and helped update the project documentation.

- **Julian Wang:** Open-Meteo weather integration, weather models, Forecast screens, activity recommendations, Plans interface, local RSVP system, and feature integration.
- **Adrian Zacapala:** City Search, Geocoding API integration, Favorites, and the activity database model.

## Course

**CPSC 411 – iOS Mobile Development**  
California State University, Fullerton
