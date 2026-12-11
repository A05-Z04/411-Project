# Weather Activity Planner

Weather Activity Planner is an iOS app built for **CPSC 411 – iOS Mobile Development** at **California State University, Fullerton**. It brings weather forecasts and activity planning into one place, so users can check conditions before making plans.

The app is written in Swift with SwiftUI. It uses the **Open-Meteo APIs** for weather and city lookup, **SwiftData** for locally saved records, and **AppStorage** for preferences.

## Features

- **Home:** See current conditions for a preferred city, today's highs and lows, rain chance, and upcoming activities.
- **Forecast:** Check current weather, the next 24 hours, and a seven-day forecast. Tap a day for details and a weather-based activity recommendation.
- **City Search:** Look up cities using the Open-Meteo Geocoding API, select a city to view its forecast, or make it the home city.
- **Favorites:** Save and remove cities for quick access to their weather.
- **Plans:** Create, edit, and delete activities with a title, date, city, indoor/outdoor choice, and optional notes. Start a plan directly from the forecast day-details screen.
- **RSVPs:** Add friends to a plan, track **Pending**, **Going**, and **Declined** responses, and see response totals. This is a *local RSVP tracker*, not a real invitation or messaging service.
- **Settings:** Choose Light, Dark, or System appearance; Fahrenheit or Celsius; weather-themed backgrounds; automatic refresh; and location/home-city preferences.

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
| Xcode | Building, running, and testing the iOS app |
| Open-Meteo Forecast API | Current, hourly, and daily weather |
| Open-Meteo Geocoding API | Searching cities and their coordinates |
| SwiftData | Locally saving favorite cities, activities, and invitations |
| AppStorage / UserDefaults | Preferences such as appearance, units, and home city |
| XCTest | Automated tests for models and recommendation logic |
| Git and GitHub | Collaboration, commits, branches, and pull requests |

## How It Works

### Weather and city lookup

1. A user chooses a city, or uses their device location if permission is granted.
2. The app obtains that location's latitude and longitude. City Search uses the Open-Meteo Geocoding API.
3. `WeatherService.swift` makes an asynchronous `URLSession` request to the Open-Meteo Forecast API.
4. `JSONDecoder` converts the JSON response into `Codable` models in `WeatherResponse.swift`.
5. `ForecastViewModel.swift` manages weather data, loading states, and errors; SwiftUI displays the result.
6. The selected day's forecast can be passed to the planning form. `ActivityWeatherRecommendation.swift` supplies a rule-based suggestion based on temperature, weather code, and precipitation probability.

The app requests weather when needed rather than building its own permanent weather database.

### Local storage and personalization

The app stores user-specific data on the device:

- `FavoriteCity`: Saved cities, their identifying information, and coordinates.
- `dbActivity`: Activity title, date/time, city, coordinates, indoor/outdoor setting, and notes.
- `ActivityInvitation`: Friend name, RSVP status, and the ID of the associated activity.

SwiftData stores those records so they can be retrieved after the app closes and reopens. The RSVP screen links invitations to a saved plan by activity ID, and removing a plan removes its associated local invitations.

Smaller preferences are kept with `@AppStorage`, including the selected home city, temperature units, and appearance settings. The app does not require user accounts or a separate cloud database.

### SwiftUI design

The app uses `TabView` for its five main tabs (**Home**, **Forecast**, **Search**, **Favorites**, **Plans**) and uses `NavigationStack`, `NavigationLink`, and sheets to open supporting screens. It also uses `List`, `Form`, `TextField`, `DatePicker`, `Toggle`, `Picker`, `Button`, `ScrollView`, and alerts.

State-management tools include `@State`, `@StateObject`, `@Published`, `@Query`, and `@AppStorage`. Weather cards fade into view, and weather-based backgrounds animate when conditions change. Motion is reduced when the system's **Reduce Motion** preference is enabled. The app supports Light and Dark appearances.

## How to Run

1. Install Xcode on a Mac with an available iPhone simulator.
2. Clone this repository:

   ```bash
   git clone https://github.com/A05-Z04/411-Project.git
   cd 411-Project
   ```

3. Open the **entire Xcode project**:

   ```bash
   open WeatherActivityPlanner/WeatherActivityPlanner.xcodeproj
   ```

4. Select the `WeatherActivityPlanner` scheme and an iPhone simulator.
5. Press **Command + B** to build, then **Command + R** to run.
6. Optionally allow location access; city search can be used without it.

An internet connection is needed for fresh API weather and city search results. No personal API key is required for the Open-Meteo endpoints used by this project.

## Testing

The repository includes tests covering weather JSON decoding, weather-code interpretation, weather recommendations, and activity model behavior. During development, we also manually checked the main navigation, forecast display, city search, favorites, activity creation/editing/deletion, RSVP status changes, and settings.

In Xcode, use **Command + U** to run the available test suite. Build and test results depend on the selected Xcode version, simulator, and local environment.

## Known Limitations

- Open-Meteo provides a limited forecast window, so a future activity may be saved without weather data for its date.
- Current weather and city lookups require a network connection.
- Favorites, activities, and RSVP data are stored locally and do not automatically sync to other devices.
- RSVPs are tracked by the user inside the app. No messages, invitations, or push notifications are sent to friends.
- Activity recommendations are based on predefined weather rules, not machine learning.

## Challenges and What We Learned

A major challenge was handling asynchronous API requests while keeping loading, error, and forecast screens responsive. We also worked with JSON models, optional hourly values, date and time formatting, and passing a selected forecast date into the activity form.

As a team, we merged independently developed features into one Xcode project, resolved integration and navigation issues, and tested how SwiftData records behaved across screens. The project gave us practice with SwiftUI, networking, local persistence, tests, Git branches, and pull requests.


## Extra Credit: Weekly Precipitation Chart

The Forecast tab uses Swift Charts to compare seven days of Open-Meteo data for the selected city. Each bar shows that day's highest hourly chance of precipitation. The chart highlights the lowest values in teal so users can compare dates for outdoor plans.

<img src="screenshots/weekly-precipitation.png" width="260" alt="Weekly Precipitation Chart">

In the iPhone simulator, we verified that all seven percentages and weather icons matched the forecast list for Santa Ana.

## Team

- **Sahil Modi:** Home screen, navigation, Settings, appearance, location improvements, and UI animation.
- **Julian Wang:** Open-Meteo weather integration, weather models, Forecast screens, activity recommendations, Plans interface, local RSVP system, and feature integration.
- **Adrian Zacapala:** City Search, Geocoding API integration, Favorites, and the activity database model.

## Course

**CPSC 411 – iOS Mobile Development**  
California State University, Fullerton
