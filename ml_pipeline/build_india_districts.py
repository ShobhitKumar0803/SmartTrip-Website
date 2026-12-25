import html
import json
import os
import re
import time
import requests

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "data")
CACHE_DIR = os.path.join(DATA_DIR, "cache")
OUTPUT_PATH = os.path.join(DATA_DIR, "india_districts.json")
GEOJSON_CACHE = os.path.join(CACHE_DIR, "india_district.geojson")
DISTRICTS_SOURCE_CACHE = os.path.join(CACHE_DIR, "states_and_districts.json")
GEOCODE_CACHE = os.path.join(CACHE_DIR, "geocode_cache.json")

DISTRICTS_URL = (
    "https://raw.githubusercontent.com/sab99r/"
    "Indian-States-And-Districts/master/states-and-districts.json"
)
GEOJSON_URL = (
    "https://raw.githubusercontent.com/geohacker/india/"
    "master/district/india_district.geojson"
)
GEOCODE_URL = "https://geocoding-api.open-meteo.com/v1/search"

STATE_ALIASES = {
    "Chandigarh (UT)": "Chandigarh",
    "Delhi (NCT)": "Delhi",
    "Lakshadweep (UT)": "Lakshadweep",
    "Puducherry (UT)": "Puducherry",
    "Orissa": "Odisha",
    "Uttaranchal": "Uttarakhand",
    "Andaman and Nicobar": "Andaman and Nicobar Islands",
}

DISTRICT_FALLBACK_QUERIES = {
    "South Twenty Four Parganas": "Alipore",
    "North Twenty Four Parganas": "Barasat",
    "Purba Medinipur": "Tamluk",
    "Paschim Medinipur": "Midnapore",
    "Paschim Bardhaman": "Asansol",
    "Purba Bardhaman": "Bardhaman",
    "Dakshin Dinajpur": "Balurghat",
    "Uttar Dinajpur": "Raiganj",
    "Cooch Behar": "Cooch Behar",
    "Howrah": "Howrah",
    "Hooghly": "Chinsurah",
    "Nadia": "Krishnanagar",
    "Kaimur (Bhabua)": "Bhabua",
    "Purbi Champaran": "Motihari",
    "Pashchim Champaran": "Bettiah",
    "Kaimur": "Bhabua",
    "Bhojpur": "Arrah",
    "Saran": "Chhapra",
    "Vaishali": "Hajipur",
    "Nalanda": "Bihar Sharif",
    "Rohtas": "Sasaram",
    "YSR": "Kadapa",
    "YSR Kadapa": "Kadapa",
    "Sivasagar": "Sibsagar",
    "East Champaran (Motihari)": "Motihari",
    "West Champaran": "Bettiah",
    "Kabirdham (Kawardha)": "Kawardha",
    "Rajnandgaon": "Raj Nandgaon",
    "Dadra & Nagar Haveli": "Silvassa",
    "Tapi (Vyara)": "Vyara",
    "Lahaul & Spiti": "Keylong",
    "Bandipore": "Bandipora",
    "Baramulla": "Baramula",
    "Budgam": "Badgam",
    "Bengaluru (Bangalore) Rural": "Devanahalli",
    "Bengaluru (Bangalore) Urban": "Bengaluru",
    "Chikballapur": "Chikkaballapur",
    "Uttara Kannada (Karwar)": "Karwar",
    "Chethlath": "Kavaratti",
    "Kadmath": "Kavaratti",
    "Kilthan": "Kavaratti",
    "Buldhana": "Buldana",
    "Imphal East": "Porompat",
    "Imphal West": "Imphal",
    "Sahibzada Ajit Singh Nagar (Mohali)": "Mohali",
    "East Sikkim": "Gangtok",
    "Viluppuram": "Villupuram",
    "Jayashankar Bhoopalpally": "Bhupalpally",
    "Mahabubnagar": "Mahbubnagar",
    "Kanpur Nagar": "Kanpur",
    "Kanshiram Nagar (Kasganj)": "Kasganj",
    "Shamali (Prabuddh Nagar)": "Shamli",
    "Alipurduar": "Alipur Duar",
    "Paschim Medinipur (West Medinipur)": "Midnapore",
    "Purba Medinipur (East Medinipur)": "Tamluk",
    "Sri Potti Sriramulu Nellore": "Nellore",
    "Visakhapatnam": "Visakhapatnam",
    "East Godavari": "Kakinada",
    "West Godavari": "Eluru",
    "Krishna": "Machilipatnam",
    "Kanyakumari": "Nagercoil",
    "Thoothukudi": "Thoothukudi",
    "Tiruchirappalli": "Tiruchirappalli",
    "The Nilgiris": "Ooty",
    "Nilgiris": "Ooty",
    "Kodagu": "Madikeri",
    "Uttara Kannada": "Karwar",
    "Dakshina Kannada": "Mangaluru",
    "Chikkamagaluru": "Chikmagalur",
    "Chamarajanagar": "Chamarajanagar",
    "Vijayapura": "Bijapur",
    "Kalaburagi": "Gulbarga",
    "Shivamogga": "Shimoga",
    "Belagavi": "Belgaum",
    "Ballari": "Bellary",
    "Mysuru": "Mysore",
    "Bengaluru Urban": "Bengaluru",
    "Bengaluru Rural": "Devanahalli",
    "Tumakuru": "Tumkur",
    "Idukki": "Painavu",
    "Wayanad": "Kalpetta",
    "Ernakulam": "Kochi",
    "Alappuzha": "Alappuzha",
    "Pathanamthitta": "Pathanamthitta",
    "Malappuram": "Malappuram",
    "Kasaragod": "Kasaragod",
    "Lahaul and Spiti": "Keylong",
    "Kinnaur": "Reckong Peo",
    "Sirmaur": "Nahan",
    "Kangra": "Dharamshala",
    "Kullu": "Kullu",
    "Udham Singh Nagar": "Rudrapur",
    "Pauri Garhwal": "Pauri",
    "Tehri Garhwal": "New Tehri",
    "Kachchh": "Bhuj",
    "Gir Somnath": "Veraval",
    "Devbhoomi Dwarka": "Khambhalia",
    "Banaskantha": "Palanpur",
    "Sabarkantha": "Himmatnagar",
    "Panchmahal": "Godhra",
    "Mahisagar": "Lunawada",
    "Chhota Udaipur": "Chhota Udaipur",
    "Aravalli": "Modasa",
    "Mumbai City": "Mumbai",
    "Mumbai Suburban": "Bandra",
    "Raigad": "Alibag",
    "Sindhudurg": "Oros",
    "Ratnagiri": "Ratnagiri",
    "Palghar": "Palghar",
    "Dadra and Nagar Haveli": "Silvassa",
    "Daman": "Daman",
    "Diu": "Diu",
    "North and Middle Andaman": "Mayabunder",
    "South Andaman": "Port Blair",
    "Nicobar": "Car Nicobar",
    "East Khasi Hills": "Shillong",
    "West Khasi Hills": "Nongstoin",
    "South West Khasi Hills": "Mawkyrwat",
    "Ri Bhoi": "Nongpoh",
    "East Garo Hills": "Williamnagar",
    "West Garo Hills": "Tura",
    "South Garo Hills": "Baghmara",
    "North Garo Hills": "Resubelpara",
    "South West Garo Hills": "Ampati",
    "East Jaintia Hills": "Khliehriat",
    "West Jaintia Hills": "Jowai",
    "Leh": "Leh",
    "Kargil": "Kargil",
    "Samba": "Samba",
    "Ramban": "Ramban",
    "Kishtwar": "Kishtwar",
    "Reasi": "Reasi",
    "Bandipora": "Bandipore",
    "Ganderbal": "Ganderbal",
    "Kulgam": "Kulgam",
    "Shopian": "Shupiyan",
    "Nuh": "Nuh",
    "Charkhi Dadri": "Charkhi Dadri",
    "Gurugram": "Gurgaon",
    "Ayodhya": "Faizabad",
    "Prayagraj": "Allahabad",
    "Amethi": "Gauriganj",
    "Amroha": "Amroha",
    "Hapur": "Hapur",
    "Shamli": "Shamli",
    "Sambhal": "Sambhal",
    "Kasganj": "Kasganj",
    "Gautam Buddha Nagar": "Noida",
    "Sant Kabir Nagar": "Khalilabad",
    "Siddharthnagar": "Naugarh",
    "Kushinagar": "Padrauna",
    "Maharajganj": "Maharajganj",
    "Bhadohi": "Gyanpur",
    "Agar Malwa": "Agar",
    "Alirajpur": "Alirajpur",
    "Anuppur": "Anuppur",
    "Ashoknagar": "Ashoknagar",
    "Singrauli": "Waidhan",
    "Balod": "Balod",
    "Baloda Bazar": "Baloda Bazar",
    "Balrampur": "Balrampur",
    "Bemetara": "Bemetara",
    "Gariyaband": "Gariaband",
    "Kondagaon": "Kondagaon",
    "Mungeli": "Mungeli",
    "Sukma": "Sukma",
    "Surajpur": "Surajpur",
    "Kabeerdham": "Kawardha",
    "Seraikela-Kharsawan": "Seraikela",
    "East Singhbhum": "Jamshedpur",
    "West Singhbhum": "Chaibasa",
    "Khunti": "Khunti",
    "Ramgarh": "Ramgarh",
    "Saraikela Kharsawan": "Seraikela",
    "Subarnapur": "Sonepur",
    "Kendrapara": "Kendrapara",
    "Jagatsinghapur": "Jagatsinghpur",
    "Nabarangpur": "Nabarangpur",
    "Nuapada": "Nuapada",
    "Kandhamal": "Phulbani",
    "Kamrup Metropolitan": "Guwahati",
    "Kamrup": "Amingaon",
    "Karbi Anglong": "Diphu",
    "West Karbi Anglong": "Hamren",
    "Dima Hasao": "Haflong",
    "Charaideo": "Sonari",
    "Hojai": "Hojai",
    "Majuli": "Garamur",
    "South Salmara-Mankachar": "Hatsingimari",
    "Biswanath": "Biswanath Chariali",
    "Baksa": "Mushalpur",
    "Chirang": "Kajalgaon",
    "Udalguri": "Udalguri",
    "Jayashankar Bhupalapally": "Bhupalpally",
    "Jogulamba Gadwal": "Gadwal",
    "Komaram Bheem Asifabad": "Asifabad",
    "Mahabubabad": "Mahabubabad",
    "Mancherial": "Mancherial",
    "Nagarkurnool": "Nagarkurnool",
    "Nirmal": "Nirmal",
    "Peddapalli": "Peddapalli",
    "Rajanna Sircilla": "Sircilla",
    "Rangareddy": "Hyderabad",
    "Sangareddy": "Sangareddy",
    "Siddipet": "Siddipet",
    "Suryapet": "Suryapet",
    "Vikarabad": "Vikarabad",
    "Wanaparthy": "Wanaparthy",
    "Warangal Rural": "Warangal",
    "Warangal Urban": "Warangal",
    "Yadadri Bhuvanagiri": "Bhongir",
    "Bhadradri Kothagudem": "Kothagudem",
    "Jagtial": "Jagtial",
    "Jangaon": "Jangaon",
    "Kamareddy": "Kamareddy",
    "Medchal": "Medchal",
    "Khowai": "Khowai",
    "Sepahijala": "Bishramganj",
    "Gomati": "Udaipur",
    "Unakoti": "Kailashahar",
    "Kamle": "Raga",
    "Kra Daadi": "Jamin",
    "Longding": "Longding",
    "Namsai": "Namsai",
    "Siang": "Boleng",
    "Lower Siang": "Likabali",
    "Upper Siang": "Yingkiong",
    "East Siang": "Pasighat",
    "West Siang": "Aalo",
    "Upper Subansiri": "Daporijo",
    "Lower Subansiri": "Ziro",
    "Lower Dibang Valley": "Roing",
    "Dibang Valley": "Anini",
    "Anjaw": "Hawai",
    "Kurung Kumey": "Koloriang",
    "Kiphire": "Kiphire",
    "Longleng": "Longleng",
    "Peren": "Peren",
    "Saitual": "Saitual",
    "Khawzawl": "Khawzawl",
    "Hnahthial": "Hnahthial",
    "Jiribam": "Jiribam",
    "Kakching": "Kakching",
    "Kamjong": "Kamjong",
    "Kangpokpi": "Kangpokpi",
    "Noney": "Noney",
    "Pherzawl": "Pherzawl",
    "Tengnoupal": "Tengnoupal",
    "South Delhi": "Saket",
    "North Delhi": "Alipur",
    "East Delhi": "Preet Vihar",
    "West Delhi": "Rajouri Garden",
    "Central Delhi": "Daryaganj",
    "New Delhi": "New Delhi",
    "North East Delhi": "Shahdara",
    "North West Delhi": "Kanjhawala",
    "South East Delhi": "Defence Colony",
    "South West Delhi": "Dwarka",
    "Shahdara": "Shahdara",
    "Central": "New Delhi",
    "Mahe": "Mahe",
    "Yanam": "Yanam",
    "Karaikal": "Karaikal",
}

COORDINATE_OVERRIDES = {
    ("Arunachal Pradesh", "Tawang"): (27.5861, 91.8594, 3048.0),
    ("Delhi", "West Delhi"): (28.6518, 77.1025, 215.0),
    ("Himachal Pradesh", "Kullu"): (32.2432, 77.1892, 2050.0),
    ("Himachal Pradesh", "Lahaul & Spiti"): (32.2461, 78.0349, 3650.0),
    ("Jammu and Kashmir", "Bandipore"): (34.4167, 74.6431, 1590.0),
    ("Jharkhand", "Seraikela-Kharsawan"): (22.6992, 85.9317, 195.0),
    ("Karnataka", "Chikballapur"): (13.4355, 77.7279, 915.0),
    ("Ladakh", "Kargil"): (34.5539, 76.1349, 2676.0),
    ("Manipur", "Imphal East"): (24.8256, 93.9626, 786.0),
    ("Manipur", "Noney"): (24.8617, 93.6214, 830.0),
    ("Telangana", "Kamareddy"): (18.3204, 78.3418, 460.0),
    ("Telangana", "Mahabubabad"): (17.5983, 80.0022, 185.0),
    ("Telangana", "Nagarkurnool"): (16.4831, 78.3206, 445.0),
    ("Telangana", "Rajanna Sircilla"): (18.3872, 78.8074, 340.0),
    ("Telangana", "Sangareddy"): (17.6194, 78.0816, 495.0),
}

MOUNTAIN_STATES = {
    "Himachal Pradesh",
    "Uttarakhand",
    "Jammu and Kashmir",
    "Ladakh",
    "Sikkim",
    "Arunachal Pradesh",
    "Meghalaya",
    "Nagaland",
    "Manipur",
    "Mizoram",
}

MOUNTAIN_DISTRICTS = {
    "Darjeeling",
    "Kalimpong",
    "Kodagu",
    "Idukki",
    "Wayanad",
    "The Nilgiris",
    "Nilgiris",
    "Dima Hasao",
    "Karbi Anglong",
    "West Karbi Anglong",
}

COASTAL_STATES = {
    "Goa",
    "Lakshadweep",
    "Andaman and Nicobar Islands",
    "Puducherry",
    "Dadra and Nagar Haveli and Daman and Diu",
}

COASTAL_DISTRICTS = {
    "Mumbai City",
    "Mumbai Suburban",
    "Thane",
    "Palghar",
    "Raigad",
    "Ratnagiri",
    "Sindhudurg",
    "Uttara Kannada",
    "Udupi",
    "Dakshina Kannada",
    "Kasaragod",
    "Kannur",
    "Kozhikode",
    "Malappuram",
    "Thrissur",
    "Ernakulam",
    "Alappuzha",
    "Kollam",
    "Thiruvananthapuram",
    "Kanyakumari",
    "Tirunelveli",
    "Thoothukudi",
    "Ramanathapuram",
    "Pudukkottai",
    "Thanjavur",
    "Tiruvarur",
    "Nagapattinam",
    "Cuddalore",
    "Viluppuram",
    "Kanchipuram",
    "Chennai",
    "Thiruvallur",
    "Sri Potti Sriramulu Nellore",
    "Prakasam",
    "Guntur",
    "Krishna",
    "West Godavari",
    "East Godavari",
    "Visakhapatnam",
    "Vizianagaram",
    "Srikakulam",
    "Ganjam",
    "Puri",
    "Khordha",
    "Jagatsinghapur",
    "Kendrapara",
    "Bhadrak",
    "Balasore",
    "Purba Medinipur",
    "South Twenty Four Parganas",
    "North Twenty Four Parganas",
    "Valsad",
    "Navsari",
    "Surat",
    "Bharuch",
    "Anand",
    "Bhavnagar",
    "Amreli",
    "Gir Somnath",
    "Junagadh",
    "Porbandar",
    "Devbhoomi Dwarka",
    "Jamnagar",
    "Morbi",
}

DESERT_DISTRICTS = {
    "Jaisalmer",
    "Barmer",
    "Bikaner",
    "Jodhpur",
    "Churu",
    "Nagaur",
    "Jalore",
    "Hanumangarh",
    "Sri Ganganagar",
    "Pali",
    "Sirohi",
    "Jhunjhunu",
    "Sikar",
    "Kachchh",
}

PLATEAU_STATES = {
    "Telangana",
    "Jharkhand",
    "Chhattisgarh",
    "Madhya Pradesh",
    "Maharashtra",
    "Karnataka",
    "Andhra Pradesh",
}

PLAINS_STATES = {
    "Punjab",
    "Haryana",
    "Chandigarh",
    "Delhi",
    "Uttar Pradesh",
    "Bihar",
    "Assam",
    "Tripura",
    "West Bengal",
    "Tamil Nadu",
    "Odisha",
    "Gujarat",
    "Kerala",
    "Rajasthan",
}


def normalize_key(text):
    cleaned = re.sub(r"\([^)]*\)", "", text or "")
    cleaned = re.sub(r"[^a-z0-9]+", " ", cleaned.lower()).strip()
    return cleaned


def compute_geometry_centroid(geometry):
    coords = []
    geom_type = geometry.get("type")
    raw_coords = geometry.get("coordinates", [])

    def collect(points):
        for item in points:
            if isinstance(item, (list, tuple)) and item:
                if isinstance(item[0], (int, float)):
                    coords.append((float(item[1]), float(item[0])))
                else:
                    collect(item)

    if geom_type in ("Polygon", "MultiPolygon"):
        collect(raw_coords)
    if not coords:
        return None
    lats = [c[0] for c in coords]
    lons = [c[1] for c in coords]
    return round((min(lats) + max(lats)) / 2.0, 4), round((min(lons) + max(lons)) / 2.0, 4)


def load_or_fetch_json(url, cache_path):
    if os.path.exists(cache_path):
        with open(cache_path, "r", encoding="utf-8") as f:
            return json.load(f)
    response = requests.get(
        url,
        headers={"User-Agent": "SmartTripIndiaPipeline/1.0"},
        timeout=30,
    )
    response.raise_for_status()
    payload = response.json()
    os.makedirs(os.path.dirname(cache_path), exist_ok=True)
    with open(cache_path, "w", encoding="utf-8") as f:
        json.dump(payload, f)
    return payload


def build_state_district_catalog():
    raw = load_or_fetch_json(DISTRICTS_URL, DISTRICTS_SOURCE_CACHE)
    states_map = {}

    for entry in raw.get("states", []):
        raw_state = html.unescape(entry.get("state", "")).strip()
        state_name = STATE_ALIASES.get(raw_state, raw_state)
        districts = [
            re.sub(r"\s+", " ", html.unescape(d)).strip()
            for d in entry.get("districts", [])
            if d.strip()
        ]

        if state_name in ("Dadra and Nagar Haveli (UT)", "Daman and Diu (UT)"):
            state_name = "Dadra and Nagar Haveli and Daman and Diu"

        bucket = states_map.setdefault(state_name, [])
        for dist in districts:
            if state_name == "Jammu and Kashmir" and dist in ("Leh", "Kargil"):
                states_map.setdefault("Ladakh", []).append(dist)
                continue
            if dist not in bucket:
                bucket.append(dist)

    andaman_bucket = states_map.setdefault("Andaman and Nicobar Islands", [])
    for dist in ("Nicobar", "North and Middle Andaman", "South Andaman"):
        if dist not in andaman_bucket:
            andaman_bucket.append(dist)

    ordered = []
    for state_name in sorted(states_map.keys()):
        for dist in sorted(set(states_map[state_name])):
            ordered.append((state_name, dist))
    return ordered


def build_geojson_lookup():
    geojson = load_or_fetch_json(GEOJSON_URL, GEOJSON_CACHE)
    exact_lookup = {}
    name_only_lookup = {}

    for feature in geojson.get("features", []):
        props = feature.get("properties", {})
        raw_state = STATE_ALIASES.get(
            str(props.get("NAME_1", "")),
            str(props.get("NAME_1", "")),
        )
        raw_dist = str(props.get("NAME_2", ""))
        centroid = compute_geometry_centroid(feature.get("geometry", {}))
        if not centroid:
            continue
        s_key = normalize_key(raw_state)
        d_key = normalize_key(raw_dist)
        exact_lookup[(s_key, d_key)] = centroid
        name_only_lookup.setdefault(d_key, centroid)

        if raw_dist == "Andaman Islands":
            exact_lookup[(normalize_key("Andaman and Nicobar Islands"), normalize_key("South Andaman"))] = (11.6234, 92.7265)
            exact_lookup[(normalize_key("Andaman and Nicobar Islands"), normalize_key("North and Middle Andaman"))] = (12.6600, 92.8500)
        elif raw_dist == "Nicobar Islands":
            exact_lookup[(normalize_key("Andaman and Nicobar Islands"), normalize_key("Nicobar"))] = centroid

    return exact_lookup, name_only_lookup


def geocode_with_open_meteo(query, state_name, cache):
    cache_key = f"{normalize_key(state_name)}::{normalize_key(query)}"
    if cache_key in cache:
        return cache[cache_key]

    results = []
    for attempt in range(4):
        try:
            resp = requests.get(
                GEOCODE_URL,
                params={
                    "name": query,
                    "count": 10,
                    "language": "en",
                    "format": "json",
                },
                timeout=15,
            )
            if resp.status_code == 429:
                time.sleep(1.0 * (2 ** attempt))
                continue
            resp.raise_for_status()
            results = resp.json().get("results", []) or []
            break
        except requests.RequestException:
            time.sleep(0.5 * (2 ** attempt))

    indian = [r for r in results if r.get("country_code") == "IN"]
    chosen = None
    norm_state = normalize_key(state_name)
    for item in indian:
        admin1 = normalize_key(str(item.get("admin1", "")))
        if norm_state and (norm_state in admin1 or admin1 in norm_state):
            chosen = item
            break
    if chosen is None and indian:
        chosen = indian[0]

    record = None
    if chosen is not None:
        record = {
            "lat": round(float(chosen["latitude"]), 4),
            "lon": round(float(chosen["longitude"]), 4),
            "elevation": float(chosen.get("elevation", 0.0) or 0.0),
        }

    cache[cache_key] = record
    time.sleep(0.06)
    return record


def resolve_coordinates(state_name, district_name, exact_geo, name_geo, geocode_cache):
    if (state_name, district_name) in COORDINATE_OVERRIDES:
        return COORDINATE_OVERRIDES[(state_name, district_name)]

    s_key = normalize_key(state_name)
    d_key = normalize_key(district_name)

    if (s_key, d_key) in exact_geo:
        lat, lon = exact_geo[(s_key, d_key)]
        return lat, lon, None

    alt_query = DISTRICT_FALLBACK_QUERIES.get(district_name)
    if alt_query:
        alt_key = normalize_key(alt_query)
        if (s_key, alt_key) in exact_geo:
            lat, lon = exact_geo[(s_key, alt_key)]
            return lat, lon, None

    if d_key in name_geo and state_name not in ("Delhi", "Lakshadweep"):
        lat, lon = name_geo[d_key]
        return lat, lon, None

    queries = []
    if alt_query:
        queries.append(alt_query)
    stripped = re.sub(r"\([^)]*\)", "", district_name).strip()
    paren_match = re.search(r"\(([^)]+)\)", district_name)
    if paren_match:
        queries.append(paren_match.group(1).strip())
    if stripped and stripped not in queries:
        queries.append(stripped)
    queries.append(f"{stripped} {state_name}")

    for q in queries:
        hit = geocode_with_open_meteo(q, state_name, geocode_cache)
        if hit is not None:
            return hit["lat"], hit["lon"], hit["elevation"]

    return None, None, None


def classify_terrain(state_name, district_name, lat, lon, elevation):
    if district_name in DESERT_DISTRICTS:
        return "desert"
    if state_name in COASTAL_STATES or district_name in COASTAL_DISTRICTS:
        return "coastal"
    if (
        state_name in MOUNTAIN_STATES
        or district_name in MOUNTAIN_DISTRICTS
        or (elevation is not None and elevation >= 750)
    ):
        return "mountain"
    if state_name in PLATEAU_STATES:
        return "plateau"
    if state_name == "Assam" and lat < 25.8 and lon > 92.5:
        return "mountain"
    if state_name in PLAINS_STATES:
        return "plains"
    return "plains"


def main():
    os.makedirs(CACHE_DIR, exist_ok=True)
    catalog = build_state_district_catalog()
    exact_geo, name_geo = build_geojson_lookup()

    if os.path.exists(GEOCODE_CACHE):
        with open(GEOCODE_CACHE, "r", encoding="utf-8") as f:
            geocode_cache = json.load(f)
    else:
        geocode_cache = {}

    resolved = []
    unresolved = []
    states_seen = set()

    for idx, (state_name, district_name) in enumerate(catalog):
        lat, lon, elevation = resolve_coordinates(
            state_name,
            district_name,
            exact_geo,
            name_geo,
            geocode_cache,
        )
        if lat is None or lon is None:
            unresolved.append({"state": state_name, "district": district_name})
            continue

        states_seen.add(state_name)
        terrain = classify_terrain(
            state_name,
            district_name,
            lat,
            lon,
            elevation,
        )
        resolved.append(
            {
                "state": state_name,
                "district": district_name,
                "latitude": lat,
                "longitude": lon,
                "terrain_type": terrain,
            }
        )

        if (idx + 1) % 100 == 0:
            with open(GEOCODE_CACHE, "w", encoding="utf-8") as f:
                json.dump(geocode_cache, f)

    with open(GEOCODE_CACHE, "w", encoding="utf-8") as f:
        json.dump(geocode_cache, f)

    with open(OUTPUT_PATH, "w", encoding="utf-8") as f:
        json.dump(resolved, f, indent=2)

    terrain_counts = {}
    for row in resolved:
        t = row["terrain_type"]
        terrain_counts[t] = terrain_counts.get(t, 0) + 1

    print(f"States & UTs covered: {len(states_seen)}")
    print(f"Districts resolved: {len(resolved)}")
    print(f"Districts skipped/unresolved: {len(unresolved)}")
    print(f"Terrain distribution: {terrain_counts}")
    if unresolved:
        print("Unresolved entries:")
        for item in unresolved:
            print(f"  - {item['state']}: {item['district']}")
    print(f"Saved dataset to: {OUTPUT_PATH}")


if __name__ == "__main__":
    main()
