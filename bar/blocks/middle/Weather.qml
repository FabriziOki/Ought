pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    // False until the first reading, cached or fetched
    property bool loaded: false
    // ms, wall clock
    property real updatedAt: 0
    // Older than 2h
    readonly property bool stale: loaded && clock.date.getTime() - updatedAt > 2 * 3600000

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

    readonly property string url: "https://api.open-meteo.com/v1/forecast" +
        "?latitude=-25.27&longitude=-57.49" +
        "&current=temperature_2m,apparent_temperature,relativehumidity_2m,weathercode,uv_index,windspeed_10m" +
        "&hourly=precipitation_probability" +
        "&daily=weathercode,temperature_2m_max,temperature_2m_min,precipitation_probability_max,uv_index_max,sunrise,sunset" +
        "&timezone=America%2FAsuncion" +
        "&forecast_days=3"

    readonly property int refreshMs: 30 * 60000
    property int failures: 0
    property var request: null

    readonly property bool online: Networking.devices.values.some(d => d.connected)

    // WMO codes
    function descFromCode(code) {
        if (!loaded)               return "weather-none-available"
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

    function fetch(): void {
        if (request) return
        const xhr = new XMLHttpRequest()
        request = xhr
        timeout.restart()
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE || request !== xhr) return
            request = null
            timeout.stop()
            let w = null
            try {
                if (xhr.status === 200) w = JSON.parse(xhr.responseText)
            } catch (e) {}
            if (w?.current) {
                apply(w, Date.now())
                cache.setText(JSON.stringify({ updatedAt: updatedAt, data: w }))
                failures = 0
            } else {
                failed()
            }
        }
        xhr.open("GET", url)
        xhr.send()
    }

    function failed(): void {
        failures++
        // 30s, 1m, 2m ... up to 10m
        retry.interval = Math.min(30000 * Math.pow(2, failures - 1), 600000)
        retry.restart()
    }

    function apply(w, time: real): void {
        const c = w.current
        tempC = c.temperature_2m
        feelsLikeC = c.apparent_temperature
        humidity = c.relativehumidity_2m
        uvIndex = c.uv_index
        windspeed = c.windspeed_10m
        weatherCode = c.weathercode

        hourlyRainProb = w.hourly?.precipitation_probability?.slice(0, 24) ?? []

        const d = w.daily ?? {}
        dailyMax = d.temperature_2m_max ?? []
        dailyMin = d.temperature_2m_min ?? []
        dailyCode = d.weathercode ?? []
        dailyRainMax = d.precipitation_probability_max ?? []
        dailyUvMax = d.uv_index_max ?? []
        dailySunrise = d.sunrise ?? []
        dailySunset = d.sunset ?? []

        updatedAt = time
        loaded = true
    }

    Component.onCompleted: fetch()

    // Refetch when back online
    onOnlineChanged: if (online) reconnect.restart()

    // Last reading, shown until a new one arrives
    FileView {
        id: cache
        path: Quickshell.cachePath("weather.json")
        printErrors: false
        onLoaded: {
            try {
                const c = JSON.parse(text())
                if (!root.loaded && c.data?.current) root.apply(c.data, c.updatedAt)
            } catch (e) {}
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        // Wall clock, so it also catches up after sleep
        onDateChanged: if (date.getTime() - root.updatedAt > root.refreshMs) root.fetch()
    }

    Timer {
        id: timeout
        interval: 15000
        onTriggered: {
            const xhr = root.request
            root.request = null
            xhr?.abort()
            root.failed()
        }
    }

    Timer {
        id: retry
        onTriggered: root.fetch()
    }

    // DNS needs a moment after connecting
    Timer {
        id: reconnect
        interval: 3000
        onTriggered: {
            root.failures = 0
            root.fetch()
        }
    }
}
