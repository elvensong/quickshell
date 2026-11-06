import QtQuick
import QtQuick.Controls
import Quickshell.Io
import "../../modules/Theme"
import "../../process/LoadConfig"
import "../../themes"

Item {
    id: root

    readonly property QtObject theme: ThemeManager.currentTheme || Theme
    property var wifiInfo: null
    property var configuredLocations: {
        const weatherConfig = LoadConfig.config && LoadConfig.config.weather ? LoadConfig.config.weather : {}
        return Array.isArray(weatherConfig.locations) ? weatherConfig.locations : []
    }
    property string activeSsid: wifiInfo && wifiInfo.ssid ? wifiInfo.ssid : ""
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
    property string detailsText: "Location: " + resolvedLocation + "\n"
        + "Condition: " + weatherCondition + "\n"
        + "Type: " + weatherConditionType + "\n"
        + "Temperature: " + temperature + "\n"
        + "Feels like: " + apparentTemperature + "\n"
        + "Humidity: " + humidity + "\n"
        + "Raining: " + isRaining + "\n"
        + "Rain: " + rain + "\n"
        + "Precipitation: " + precipitation + "\n"
        + "Cloud cover: " + cloudCover + "\n"
        + "Wind: " + windSpeed + "\n"
        + "Weather code: " + weatherCode + "\n"
        + "Updated: " + updatedAt

    signal clicked(QtObject iconMA, string actionType)

    width: parent ? parent.width - 6 : 96
    height: 40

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
                    console.error("[WeatherWidget] Failed to parse forecast response:", e)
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

    Rectangle {
        id: weatherButton
        readonly property bool hovered: weatherMouseArea.containsMouse
        readonly property bool pressed: weatherMouseArea.pressed

        anchors.fill: parent
        radius: theme.wsContainer.radius
        color: pressed ? theme.selected : hovered ? theme.hover : theme.surface
        border.color: hovered || pressed ? theme.primary : theme.border
        border.width: 1
        scale: pressed ? 0.96 : 1
        clip: true

        Row {
            id: weatherRow
            anchors.centerIn: parent
            spacing: 6

            Rectangle {
                id: weatherIconBadge
                width: 28
                height: 28
                radius: 10
                color: weatherButton.hovered || weatherButton.pressed ? theme.selected : "transparent"
                border.width: weatherButton.hovered || weatherButton.pressed ? 0 : 1
                border.color: theme.border

                Text {
                    anchors.centerIn: parent
                    text: root.weatherConditionIcon !== "" ? root.weatherConditionIcon : "󰔏"
                    font.pixelSize: 19
                    font.family: "Symbols Nerd Font"
                    color: root.weatherConditionIcon !== "" ? theme.accent : theme.primary
                }
            }

            Column {
                width: Math.max(44, root.width - weatherIconBadge.width - 18)
                height: 28
                spacing: -1

                Text {
                    width: parent.width
                    height: 16
                    text: root.temperature !== "" ? root.temperature : root.status
                    font.pixelSize: 14
                    font.family: "IBM Plex Mono"
                    font.weight: 700
                    color: theme.foreground
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }

                Text {
                    width: parent.width
                    height: 12
                    text: root.weatherConditionType !== "" ? root.weatherConditionType : root.resolvedLocation
                    font.pixelSize: 9
                    font.family: theme.fontFamily
                    font.weight: 600
                    color: weatherButton.hovered || weatherButton.pressed ? theme.foreground : theme.textDisabled
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        MouseArea {
            id: weatherMouseArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                root.refreshWeather()
                root.clicked(weatherMouseArea, "weather")
            }
        }

        ToolTip.visible: weatherMouseArea.containsMouse
        ToolTip.delay: 450
        ToolTip.text: root.weatherCondition !== "" ? root.weatherCondition + " " + root.temperature : root.status

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 120
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 90
                easing.type: Easing.OutCubic
            }
        }
    }
}
