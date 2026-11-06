pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Current weather from open-meteo for the location profile matching the active Wi-Fi SSID (wm-config.json "weather").
Singleton {
    id: root

    property var configuredLocations: {
        const weatherConfig = LoadConfig.config && LoadConfig.config.weather ? LoadConfig.config.weather : {}
        return Array.isArray(weatherConfig.locations) ? weatherConfig.locations : []
    }
    property string activeSsid: InternetStatus.wifi.ssid
    property var activeLocationProfile: {
        for (const location of configuredLocations) {
            const ssids = Array.isArray(location.ssids) ? location.ssids : []
            if (ssids.indexOf(activeSsid) !== -1) {
                return location
            }
        }
        return null
    }
    property string resolvedLocation: activeLocationProfile && activeLocationProfile.name
        ? activeLocationProfile.name
        : activeSsid
    property string temperature: ""
    property string humidity: ""
    property string apparentTemperature: ""
    property string precipitation: ""
    property string rain: ""
    property string isRaining: ""
    property string windSpeed: ""
    property string cloudCover: ""
    property string weatherCode: ""
    property string weatherConditionType: ""
    property string weatherCondition: ""
    property string weatherConditionIcon: ""
    property string updatedAt: ""
    property string status: "..."

    function conditionForWeatherCode(code) {
        switch (code) {
        case 0:
            return "Clear sky"
        case 1:
            return "Mainly clear"
        case 2:
            return "Partly cloudy"
        case 3:
            return "Overcast"
        case 45:
            return "Fog"
        case 48:
            return "Depositing rime fog"
        case 51:
            return "Light drizzle"
        case 53:
            return "Moderate drizzle"
        case 55:
            return "Dense drizzle"
        case 56:
            return "Light freezing drizzle"
        case 57:
            return "Dense freezing drizzle"
        case 61:
            return "Slight rain"
        case 63:
            return "Moderate rain"
        case 65:
            return "Heavy rain"
        case 66:
            return "Light freezing rain"
        case 67:
            return "Heavy freezing rain"
        case 71:
            return "Slight snow"
        case 73:
            return "Moderate snow"
        case 75:
            return "Heavy snow"
        case 77:
            return "Snow grains"
        case 80:
            return "Slight rain showers"
        case 81:
            return "Moderate rain showers"
        case 82:
            return "Violent rain showers"
        case 85:
            return "Slight snow showers"
        case 86:
            return "Heavy snow showers"
        case 95:
            return "Thunderstorm"
        case 96:
            return "Thunderstorm with slight hail"
        case 99:
            return "Thunderstorm with heavy hail"
        default:
            return "Unknown"
        }
    }

    function conditionTypeForWeatherCode(code) {
        switch (code) {
        case 0:
        case 1:
            return "sunny"
        case 2:
            return "partly cloudy"
        case 3:
            return "cloudy"
        case 45:
        case 48:
            return "foggy"
        case 51:
        case 53:
        case 55:
        case 56:
        case 57:
            return "raining"
        case 61:
        case 63:
        case 65:
        case 66:
        case 67:
        case 80:
        case 81:
        case 82:
            return "raining"
        case 71:
        case 73:
        case 75:
        case 77:
        case 85:
        case 86:
            return "snowing"
        case 95:
        case 96:
        case 99:
            return "stormy"
        default:
            return "unknown"
        }
    }

    function iconForConditionType(conditionType) {
        switch (conditionType) {
        case "sunny":
            return "☀"
        case "partly cloudy":
            return "󰖕"
        case "cloudy":
            return ""
        case "foggy":
            return "󰖑"
        case "raining":
            return "󰖖"
        case "snowing":
            return ""
        case "stormy":
            return ""
        default:
            return conditionType === "" ? "" : "?"
        }
    }

    function clearWeatherData() {
        temperature = ""
        humidity = ""
        apparentTemperature = ""
        precipitation = ""
        rain = ""
        isRaining = ""
        windSpeed = ""
        cloudCover = ""
        weatherCode = ""
        weatherConditionType = ""
        weatherCondition = ""
        weatherConditionIcon = ""
        updatedAt = ""
    }

    function refreshWeather() {
        if (weatherProcess.running) {
            return
        }

        const profile = activeLocationProfile
        const latitude = profile ? Number(profile.latitude) : NaN
        const longitude = profile ? Number(profile.longitude) : NaN

        if (!profile || isNaN(latitude) || isNaN(longitude)) {
            clearWeatherData()
            status = ""
            return
        }

        status = "..."
        weatherProcess.command = [
            "curl",
            "-fsS",
            "https://api.open-meteo.com/v1/forecast?latitude=" + latitude + "&longitude=" + longitude + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,rain,weather_code,cloud_cover,wind_speed_10m&timezone=auto"
        ]
        weatherProcess.running = true
    }

    function scheduleRefresh() {
        weatherRefreshDebounce.restart()
    }

    Timer {
        id: weatherRefreshDebounce
        interval: 500
        repeat: false
        onTriggered: root.refreshWeather()
    }

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.scheduleRefresh()
    }

    Connections {
        target: LoadConfig
        function onConfigChanged() {
            root.scheduleRefresh()
        }
    }

    onActiveSsidChanged: root.scheduleRefresh()
    onActiveLocationProfileChanged: root.scheduleRefresh()
    Component.onCompleted: root.scheduleRefresh()

    Process {
        id: weatherProcess
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const response = JSON.parse(this.text)
                    const current = response.current || {}
                    const units = response.current_units || {}
                    const temp = Number(current.temperature_2m)
                    const rh = Number(current.relative_humidity_2m)
                    const feelsLike = Number(current.apparent_temperature)
                    const precipitation = Number(current.precipitation)
                    const rain = Number(current.rain)
                    const clouds = Number(current.cloud_cover)
                    const wind = Number(current.wind_speed_10m)

                    root.temperature = isNaN(temp) ? "" : Math.round(temp) + "°"
                    root.humidity = isNaN(rh) ? "" : Math.round(rh) + (units.relative_humidity_2m || "%")
                    root.apparentTemperature = isNaN(feelsLike) ? "" : Math.round(feelsLike) + "°"
                    root.precipitation = isNaN(precipitation) ? "" : precipitation + (units.precipitation || " mm")
                    root.rain = isNaN(rain) ? "" : rain + (units.rain || " mm")
                    root.isRaining = isNaN(rain) ? "" : rain > 0 ? "Yes" : "No"
                    root.cloudCover = isNaN(clouds) ? "" : Math.round(clouds) + (units.cloud_cover || "%")
                    root.windSpeed = isNaN(wind) ? "" : Math.round(wind) + " " + (units.wind_speed_10m || "km/h")
                    const code = Number(current.weather_code)
                    root.weatherCode = isNaN(code) ? "" : String(code)
                    root.weatherCondition = isNaN(code) ? "" : root.conditionForWeatherCode(code)
                    root.weatherConditionType = isNaN(code) ? "" : root.conditionTypeForWeatherCode(code)
                    root.weatherConditionIcon = root.iconForConditionType(root.weatherConditionType)
                    root.updatedAt = current.time || ""
                    root.status = "OK"
                } catch (e) {
                    root.clearWeatherData()
                    root.status = "ERR"
                    console.error("[Weather] Failed to parse forecast response:", e)
                }
            }
        }
        onExited: {
            if (root.status === "...") {
                root.status = "OFF"
            }
            this.running = false
        }
    }
}
