import requests
import os

DIAGRAMS = [
    {
        "name": "Figure1_Architecture.jpeg",
        "diagram": """flowchart TD
    subgraph "Mobile Device (Offline-First)"
        UI[Flutter UI]
        State[App State]
        LocalDB[(Hive Local DB)]
        SensViz[fl_chart Visuals]
    end

    subgraph "Cloud Services"
        Gemini[Gemini AI API]
        Weather[Weather API]
        Market[Mandi API]
    end

    subgraph "Physical World"
        Sensors((Sensors))
        Farmer((Farmer))
    end

    Farmer <-->|Interacts| UI
    UI <--> State
    State <-->|Read/Write| LocalDB
    Sensors -->|Telemetry| LocalDB
    LocalDB --> SensViz
    SensViz --> UI
    
    UI -.->|API Call| Gemini
    UI -.->|API Call| Weather
    UI -.->|API Call| Market

    style LocalDB fill:#f9f,stroke:#333,stroke-width:2px
    style UI fill:#bbf,stroke:#333,stroke-width:2px"""
    },
    {
        "name": "Figure2_Actionable_Intelligence.jpeg",
        "diagram": """sequenceDiagram
    participant Sensor as Sensors
    participant Hive as Hive DB
    participant UI as Flutter App
    participant Gemini as Gemini AI

    Sensor->>Hive: Logs data
    Hive-->>UI: Renders visual trends
    Farmer->>UI: Requests advice
    UI->>Gemini: Sends context prompt
    Gemini-->>UI: Returns recommendation
    UI->>Farmer: Displays localized advice"""
    },
    {
        "name": "Figure3_MultiLingual.jpeg",
        "diagram": """flowchart TD
    A[Launch App] --> B{Language Selected?}
    B -- "No" --> C[Language Screen]
    C --> |Picks Marathi| D[Set Locale State]
    B -- "Yes" --> D
    
    D --> E[Load ARB Bundle]
    
    subgraph "Localizations"
        E -.-> |app_en| EN[English]
        E -.-> |app_hi| HI[Hindi]
        E -.-> |app_gu| GU[Gujarati]
        E -.-> |app_mr| MR[Marathi]
    end
    
    MR --> F[Render UI in Marathi]
    F --> G[All modules in Marathi]"""
    }
]

import json
from io import BytesIO
from PIL import Image

out_dir = r"c:\Users\Admin\.gemini\antigravity\scratch\SAMS\kisan_sams\research_paper"

print("Downloading JPEGs using Kroki API...")
for diag in DIAGRAMS:
    payload = {
        "diagram_source": diag['diagram'],
        "diagram_type": "mermaid",
        "output_format": "png"
    }
    res = requests.post('https://kroki.io/', json=payload)
    if res.status_code == 200:
        path = os.path.join(out_dir, diag['name'])
        # open the PNG with Pillow, convert to RGB, save as JPEG
        img = Image.open(BytesIO(res.content))
        img = img.convert("RGB")
        img.save(path, "JPEG")
        print(f"✅ Saved: {path}")
    else:
        print(f"❌ Failed {diag['name']}: {res.status_code} - {res.text}")
