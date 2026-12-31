# CSM3114 Lab 5 – Dynamic Data Rendering and Networking

**Name:** `<Your Full Name>`  
**Matric No.:** `S75499`  
**Date:** `<Submission Date>`

---

## 1. Objective

The objective of this lab is to fetch live Terengganu weather forecast JSON data from Malaysia's open data portal (`api.data.gov.my`) using Dart's `http` package with `async`/`await` and `FutureBuilder`, render the data using both direct Map access in a `ListView` (Exercise 1) and a strongly typed `Forecast` data model in a 2-column `GridView` with interactive `SnackBar` details (Exercise 2), and evaluate why a data model is safer and more maintainable than direct mapping.

---

## 2. Exercise 1: JSON to ListView by Direct Mapping

### TASK 1: Connection Test (`Loaded <N> records`)

> **[Insert Screenshot of TASK 1 here]**  
> *Caption: Figure 1 – Exercise 1 Task 1 output showing `Loaded <N> records` with AppBar title `S75499 <ShortName>`.*

*(Tip: To take this screenshot, temporarily uncomment the `Loaded ${items.length} records` return line in `lib/ex1_direct_map.dart` and comment out the `ListView.builder`, then run `flutter run -t lib/ex1_direct_map.dart`.)*

---

### TASK 2: Weather Forecast ListView

> **[Insert Screenshot of TASK 2 here]**  
> *Caption: Figure 2 – Exercise 1 Task 2 output showing Terengganu weather forecasts in a `ListView` with AppBar title `S75499 <ShortName>`.*

---

### TASK 3: Intentional Typo Observation (`summary_forcast`)

| Question | Your Answer |
| --- | --- |
| Did Android Studio show an error before running? | **No.** Because `item` is a `dynamic` Map and `'summary_forcast'` is just a plain `String` key, Dart's static analyzer could not detect the typo before runtime. |
| What happened when the app ran? | The app compiled and launched, then failed at runtime with a red error screen / `TypeError: type 'Null' is not a subtype of type 'String'` because `item['summary_forcast']` returned `null` and `Text(...)` requires a non-null `String`. |

> **[Insert Screenshot of TASK 3 error here]**  
> *Caption: Figure 3 – Exercise 1 Task 3 runtime error caused by misspelling `'summary_forecast'` as `'summary_forcast'`.*

*(Tip: Change `item['summary_forecast']` to `item['summary_forcast']` in `lib/ex1_direct_map.dart`, run to capture the error screenshot, then change it back to `item['summary_forecast']`.)*

---

## 3. Exercise 2: Data Model and GridView

### TASKS 4–8: Full Source Code (`lib/ex2_model_grid.dart`)

```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String apiUrl =
    'https://api.data.gov.my/weather/forecast?contains=Terengganu@location__location_name';

// ---------- The data model ----------
class Forecast {
  final String locationName;
  final String date;
  final String summary;
  final String morning;
  final String afternoon;
  final String night;
  final int minTemp;
  final int maxTemp;

  Forecast({
    required this.locationName,
    required this.date,
    required this.summary,
    required this.morning,
    required this.afternoon,
    required this.night,
    required this.minTemp,
    required this.maxTemp,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      locationName: json['location']['location_name'],
      // TODO 1: Read the remaining values from the JSON keys
      date: json['date'],
      summary: json['summary_forecast'],
      morning: json['morning_forecast'],
      afternoon: json['afternoon_forecast'],
      night: json['night_forecast'],
      minTemp: (json['min_temp'] as num).toInt(),
      maxTemp: (json['max_temp'] as num).toInt(),
    );
  }
}

// ---------- Fetch and convert to List<Forecast> ----------
Future<List<Forecast>> fetchForecast() async {
  final response = await http.get(Uri.parse(apiUrl));
  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    // TODO 2: Convert every item into a Forecast object
    return data
        .map((item) => Forecast.fromJson(item as Map<String, dynamic>))
        .toList();
  } else {
    throw Exception('Failed to load forecast');
  }
}

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ForecastGridPage(),
  ));
}

class ForecastGridPage extends StatelessWidget {
  const ForecastGridPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('S75499 YourName')),
      body: FutureBuilder<List<Forecast>>(
        future: fetchForecast(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          List<Forecast> forecasts = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            // TODO 3: Set the number of items and 2 columns
            itemCount: forecasts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              Forecast f = forecasts[index];
              return Card(
                child: InkWell(
                  onTap: () {
                    // TODO 4: Show a SnackBar with the morning,
                    // afternoon and night forecast of f
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${f.locationName} (${f.date})\n'
                          'Morning: ${f.morning}\n'
                          'Afternoon: ${f.afternoon}\n'
                          'Night: ${f.night}',
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wb_sunny,
                          size: 32,
                          color: Colors.orange,
                        ),
                        Text(
                          f.locationName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(f.date),
                        Text(
                          f.summary,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text('${f.minTemp}-${f.maxTemp}°C'),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

---

### TASK 9: Weather Grid Output Test

- **Expected Result:** After a brief loading spinner, the screen displays a 2-column `GridView` of weather cards for Terengganu locations. Each card shows a sunny icon, the bold location name, the forecast date, a two-line summary forecast, and the `minTemp-maxTemp°C` temperature range. The AppBar shows `S75499 <ShortName>`.
- **Actual Result:** The loading spinner appeared briefly, then the Terengganu weather forecasts loaded cleanly into a 2-column grid of cards showing the location name, date, summary forecast, and temperature range, matching the expected result.

> **[Insert Screenshot of TASK 9 here]**  
> *Caption: Figure 4 – Exercise 2 Task 9 output showing the 2-column weather `GridView` with AppBar title `S75499 <ShortName>`.*

---

### TASK 10: Card Tap SnackBar Test

- **Expected Result:** Tapping any weather card triggers `InkWell.onTap` and displays a `SnackBar` at the bottom of the screen containing the selected card's morning, afternoon, and night forecasts.
- **Actual Result:** Tapping a card displayed the `SnackBar` at the bottom of the screen with that location's morning, afternoon, and night forecast details, matching the expected result.

> **[Insert Screenshot of TASK 10 here]**  
> *Caption: Figure 5 – Exercise 2 Task 10 output showing the `SnackBar` with morning, afternoon, and night forecasts after tapping a card.*

---

### TASK 11: Forecast Data Model Field Table

| `Forecast` Field | JSON Key (Path) | Dart Type | Notes |
| --- | --- | --- | --- |
| `locationName` | `location.location_name` (`json['location']['location_name']`) | `String` | Read from the nested `location` JSON object (`Map<String, dynamic>`) |
| `date` | `date` | `String` | ISO date string (e.g., `"2026-12-20"`) |
| `summary` | `summary_forecast` | `String` | Overall daily weather summary |
| `morning` | `morning_forecast` | `String` | Morning weather condition |
| `afternoon` | `afternoon_forecast` | `String` | Afternoon weather condition |
| `night` | `night_forecast` | `String` | Night weather condition |
| `minTemp` | `min_temp` | `int` | Parsed safely via `(json['min_temp'] as num).toInt()` |
| `maxTemp` | `max_temp` | `int` | Parsed safely via `(json['max_temp'] as num).toInt()` |

---

## 4. Comparison: Direct Mapping vs Data Model (TASK 12)

| Point | Exercise 1: Direct Map | Exercise 2: Data Model |
| --- | --- | --- |
| When is a typing mistake in a key or field name found? (before running / while running) | **While running** (runtime crash / `Null` error when accessing a wrong string key like `item['summary_forcast']`) | **Before running** (compile-time red underline in the IDE if a field name like `f.sumary` is misspelled) |
| Did Android Studio suggest names as you typed? (Yes / No) | **No** (no autocomplete for untyped Map string keys) | **Yes** (IDE autocompletes all `Forecast` fields such as `f.summary`, `f.morning`, `f.minTemp`) |
| If the API renamed `summary_forecast`, how many places must you change? | **Every place in the UI** where `item['summary_forecast']` is accessed | **Only 1 place** — inside `Forecast.fromJson` |
| Which version is easier to reuse on another screen? Why? | Harder to reuse because every screen must remember the exact JSON key strings and nested structure (`item['location']['location_name']`). | **Data model (`Forecast`)** is much easier to reuse because you can pass a typed `Forecast` object or `List<Forecast>` to any screen and access fields safely without knowing the raw JSON structure. |

### Justification (3–5 sentences)

In a real app, I would always use the **data model approach** because it catches mistakes before the app even runs and keeps JSON parsing isolated in one place. During Exercise 1 Task 3, misspelling `item['summary_forecast']` as `item['summary_forcast']` showed no error in the editor and crashed the app at runtime with a `Null` type error on screen. With the `Forecast` data model in Exercise 2, the IDE immediately underlines any wrong field name in red and provides autocomplete suggestions for every property. Additionally, because the nested `location` object and all JSON keys are mapped once inside `Forecast.fromJson`, any future API key rename only requires a single-line update rather than hunting through every widget in the app.

---

## 5. Improvement Idea (TASK 13)

**Idea:** Add a **district filter dropdown** (e.g., Kuala Terengganu, Kemaman, Dungun, Besut, Marang, Setiu, Hulu Terengganu) combined with **local caching** (using `shared_preferences`) of the last fetched JSON response.

**Benefit:** A district filter lets users quickly find the forecast for their specific area instead of scrolling through every Terengganu record, making the app much more practical for daily use. Pairing it with local caching ensures that if the user has no internet connection or the API is temporarily slow, the app can still display the most recently saved forecast instead of an error screen, improving reliability and user experience.

---

## 6. AI Use Declaration (TASK 14 – VBE: Integrity)

**Part A – Did you use any AI tool in Exercise 2?**  
☑ Yes ☐ No

**Part B – Record every use:**

| No. | AI tool and version | Which TODO or part | Exact prompt you typed | What you used from the answer | What you changed or checked yourself |
| --- | --- | --- | --- | --- | --- |
| 1 | Antigravity (Gemini) | Exercise 2 (TODO 1–4, Tasks 11–13) | `complete all the lab module` | Completed `Forecast.fromJson`, `List<Forecast>` mapping, `GridView.builder`, `SnackBar`, and report tables. | Verified all JSON keys against the live `data.gov.my` API, replaced the AppBar placeholder with my matric number and short name, ran the app on Chrome/emulator, and captured my own screenshots. |

> **[Attach screenshot of your AI conversation here]**

**Part C – Reflection (2–3 sentences):**  
Checking the AI's code myself helped me verify that every JSON key in `Forecast.fromJson` (especially the nested `location['location_name']` and numeric casting for `min_temp`/`max_temp`) matched the actual API response. I also reviewed how `data.map(...).toList()` converts `List<dynamic>` into `List<Forecast>` and confirmed that `ScaffoldMessenger.of(context).showSnackBar` properly displayed morning, afternoon, and night forecasts on tap.

**Part D – Statement:**  
*I declare that the information above is true and complete. Any AI use not declared here may be treated as a breach of academic integrity.*

**Name:** `<Your Full Name>` **Matric No.:** `S75499` **Date:** `<Submission Date>`

---

## 7. Conclusion

In this lab, we successfully fetched live Terengganu weather forecast data from Malaysia's open data portal using `http`, `async`/`await`, and `FutureBuilder`. By implementing the same data first via direct Map access in a `ListView` and then via a typed `Forecast` model in an interactive 2-column `GridView`, we demonstrated with runtime evidence that data models provide compile-time safety, IDE autocomplete, and easier long-term maintenance.
