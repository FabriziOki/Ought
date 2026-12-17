pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // Current
    property real tempC: 0
    property real feelsLikeC: 0
    property int humidity: 0
    property real uvIndex: 0
    property real windspeed: 0
    property int weatherCode: 0

    // Rain chance, 24h
    property var hourlyRainProb: []

    // 3 days
    property var dailyMax: []
    property var dailyMin: []
    property var dailyCode: []
    property var dailyRainMax: []
    property var dailyUvMax: []
    property var dailySunrise: []
    property var dailySunset: []

    // WMO codes
    function descFromCode(code) {
        if (code === 0)            return "stock_weather-sunny"  // Clear
        if (code <= 2)             return "stock_weather-few-clouds"  // Partly cloudy
        if (code === 3)            return "stock_weather-cloudy"  // Overcast
        if (code <= 48)            return "stock_weather-fog"  // Fog
        if (code <= 57)            return "stock_weather-showers"  // Drizzle
        if (code <= 67)            return "weather-showers-scattered"  // Rain
        if (code <= 77)            return "stock_weather-snow"  // Snow
        if (code <= 82)            return "weather-freezing-rain"  // Showers
        if (code <= 99)            return "stock_weather-storm"  // Storm
        return "weather-none-available"
    }

    Component.onCompleted: weather.running = true

    Process {
        id: weather
        command: [
            "curl", "-sL",
            "https://api.open-meteo.com/v1/forecast" +
            "?latitude=-25.27&longitude=-57.49" +
            "&current=temperature_2m,apparent_temperature,relativehumidity_2m,weathercode,uv_index,windspeed_10m" +
            "&hourly=precipitation_probability" +
            "&daily=weathercode,temperature_2m_max,temperature_2m_min,precipitation_probability_max,uv_index_max,sunrise,sunset" +
            "&timezone=America%2FAsuncion" +
            "&forecast_days=3"
        ]

        property string buffer: ""

        stdout: SplitParser {
            onRead: data => weather.buffer += data + "\n"
        }

        onExited: {
            if (weather.buffer.trim() === "") return

            try {
                const w = JSON.parse(weather.buffer)

                const c = w.current
                root.tempC      = c.temperature_2m
                root.feelsLikeC = c.apparent_temperature
                root.humidity   = c.relativehumidity_2m
                root.uvIndex    = c.uv_index
                root.windspeed  = c.windspeed_10m
                root.weatherCode = c.weathercode

                root.hourlyRainProb = w.hourly.precipitation_probability.slice(0, 24)

                root.dailyMax     = w.daily.temperature_2m_max
                root.dailyMin     = w.daily.temperature_2m_min
                root.dailyCode    = w.daily.weathercode
                root.dailyRainMax = w.daily.precipitation_probability_max
                root.dailyUvMax   = w.daily.uv_index_max
                root.dailySunrise = w.daily.sunrise
                root.dailySunset  = w.daily.sunset

            } catch (e) {
                console.error("Weather parse error:", e)
            }

            weather.buffer = ""
        }
    }

    Timer {
        interval: 2700000  // 45 min
        running: true
        repeat: true
        onTriggered: weather.running = true
    }
}
