# SkyWatch

A weather forecasting application built with Ruby on Rails that retrieves and displays weather data for a given address.

## Features

- Accept address input (city, state, ZIP code, or full address)
- Display current temperature, high/low, and weather conditions
- Cache forecast data by ZIP code for 30 minutes
- Visual indicator when results are served from cache

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        User Interface                           │
│                  (forecasts/index, show views)                  │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                     ForecastsController                         │
│                    (handles HTTP requests)                      │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                     GetForecastService                          │
│              (orchestrates geocoding + weather fetch)           │
│                    (manages caching by ZIP)                     │
└─────────────────────────────────────────────────────────────────┘
                    │                       │
                    ▼                       ▼
┌───────────────────────────┐   ┌───────────────────────────────┐
│   GeocodeAddressService   │   │     FetchWeatherService       │
│  (address → zip/lat/lon)  │   │   (lat/lon → weather data)    │
│     uses Geocoder gem     │   │   uses OpenWeatherMap API     │
└───────────────────────────┘   └───────────────────────────────┘
                    │                       │
                    ▼                       ▼
┌───────────────────────────┐   ┌───────────────────────────────┐
│   Nominatim (OSM) API     │   │     OpenWeatherMap API        │
└───────────────────────────┘   └───────────────────────────────┘
```

## Setup

### Requirements

- Ruby 3.4.x
- Rails 8.x

### Installation

```bash
git clone <repo-url>
cd skywatch
bundle install
```

### Configuration

1. Get an API key from [OpenWeatherMap](https://openweathermap.org/api)

2. Add the API key to Rails credentials:
```bash
bin/rails credentials:edit
```

Add:
```yaml
openweathermap:
  api_key: your_api_key_here
```

### Running the Application

```bash
bin/dev
```

Visit `http://localhost:3000`

### Running Tests

```bash
bundle exec rspec
```

## Future Improvements

- Extended forecast (7-day)
- Multiple weather providers with fallback
- Rate limiting for API calls
