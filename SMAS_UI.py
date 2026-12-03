import time
import tkinter as tk
from tkinter import ttk
from matplotlib.figure import Figure
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
from collections import deque
import threading
import requests
import json

# === CONFIGURATION ===
NODEMCU_IP = "10.72.196.38"  # NodeMCU's IP address
PORT = 80
UPDATE_INTERVAL = 2000  # milliseconds
MAX_DATA_POINTS = 50

# === DATA STORAGE ===
class SensorData:
    def __init__(self, maxlen=MAX_DATA_POINTS):
        self.time_data = deque(maxlen=maxlen)
        self.temp_c = deque(maxlen=maxlen)
        self.temp_f = deque(maxlen=maxlen)
        self.humidity = deque(maxlen=maxlen)
        self.heat_index_c = deque(maxlen=maxlen)
        self.moisture = deque(maxlen=maxlen)
        
        self.current_temp_c = 0
        self.current_temp_f = 0
        self.current_humidity = 0
        self.current_heat_index_c = 0
        self.current_heat_index_f = 0
        self.current_moisture = 0
        self.current_rain = False
        self.start_time = time.time()
        
    def add_data(self, temp_c, temp_f, humidity, heat_index_c, heat_index_f, moisture, rain):
        elapsed = time.time() - self.start_time
        self.time_data.append(elapsed)
        self.temp_c.append(temp_c)
        self.temp_f.append(temp_f)
        self.humidity.append(humidity)
        self.heat_index_c.append(heat_index_c)
        self.moisture.append(moisture)
        
        self.current_temp_c = temp_c
        self.current_temp_f = temp_f
        self.current_humidity = humidity
        self.current_heat_index_c = heat_index_c
        self.current_heat_index_f = heat_index_f
        self.current_moisture = moisture
        self.current_rain = rain

# === WIFI DATA FETCHER ===
class WiFiDataFetcher(threading.Thread):
    def __init__(self, ip, port, data_obj):
        super().__init__(daemon=True)
        self.ip = ip
        self.port = port
        self.url = f"http://{ip}:{port}/"
        self.data = data_obj
        self.running = True
        self.connected = False
        self.last_error = ""
        
    def run(self):
        print(f"🔄 Starting WiFi data fetcher for {self.url}")
        
        while self.running:
            try:
                # Make HTTP GET request with timeout
                response = requests.get(self.url, timeout=8)
                
                if response.status_code == 200:
                    self.connected = True
                    
                    # Parse JSON response
                    data = response.json()
                    
                    humidity = float(data.get('humidity', 0))
                    temp_c = float(data.get('tempC', 0))
                    temp_f = float(data.get('tempF', 0))
                    heat_index_c = float(data.get('heatIndexC', 0))
                    heat_index_f = float(data.get('heatIndexF', 0))
                    moisture = int(data.get('moisture', 0))
                    rain = int(data.get('rain', 0))
                    
                    self.data.add_data(temp_c, temp_f, humidity, 
                                     heat_index_c, heat_index_f, 
                                     moisture, rain == 1)
                    
                    self.last_error = ""
                    print(f"✅ Data received: {temp_c:.1f}°C, {humidity:.1f}%, Moisture: {moisture}%")
                else:
                    self.connected = False
                    self.last_error = f"HTTP {response.status_code}"
                    print(f"⚠️ HTTP Error: {response.status_code}")
                    
            except requests.exceptions.Timeout:
                self.connected = False
                self.last_error = "Timeout"
                print(f"⚠️ Request timeout to {self.url}")
            except requests.exceptions.ConnectionError:
                self.connected = False
                self.last_error = "Connection Error"
                print(f"⚠️ Connection error to {self.url}")
            except json.JSONDecodeError:
                self.connected = False
                self.last_error = "Invalid JSON"
                print(f"⚠️ Invalid JSON response from NodeMCU")
            except Exception as e:
                self.connected = False
                self.last_error = str(e)[:20]
                print(f"❌ Error fetching data: {e}")
            
            # Wait before next request
            time.sleep(2)
    
    def stop(self):
        self.running = False

# === GUI APPLICATION ===
class SensorDashboard:
    def __init__(self, root, data_obj, fetcher):
        self.root = root
        self.data = data_obj
        self.fetcher = fetcher
        self.root.title("🌡️ NodeMCU WiFi Sensor Dashboard")
        self.root.geometry("1200x800")
        self.root.configure(bg='#1e1e1e')
        
        # Style configuration
        style = ttk.Style()
        style.theme_use('clam')
        style.configure('Title.TLabel', font=('Arial', 24, 'bold'), 
                       background='#1e1e1e', foreground='#00ff00')
        style.configure('Sensor.TLabel', font=('Arial', 14), 
                       background='#2d2d2d', foreground='#ffffff', 
                       padding=15, relief='raised')
        style.configure('Value.TLabel', font=('Arial', 28, 'bold'), 
                       background='#2d2d2d', foreground='#00ff00')
        
        self.create_widgets()
        self.setup_plots()
        
    def create_widgets(self):
        # Title
        title_text = f"🌡️ ENVIRONMENTAL MONITORING SYSTEM" #(WiFi: {NODEMCU_IP})"
        title = ttk.Label(self.root, text=title_text, style='Title.TLabel')
        title.pack(pady=15)
        
        # Top frame for current values
        top_frame = tk.Frame(self.root, bg='#1e1e1e')
        top_frame.pack(fill='x', padx=20, pady=10)
        
        # Create sensor value displays
        self.temp_label = self.create_sensor_box(top_frame, "🌡️ Temperature", 0, 0)
        self.humidity_label = self.create_sensor_box(top_frame, "💧 Humidity", 0, 1)
        self.heat_index_label = self.create_sensor_box(top_frame, "🔥 Heat Index", 0, 2)
        
        self.moisture_label = self.create_sensor_box(top_frame, "🌱 Soil Moisture", 1, 0)
        self.rain_label = self.create_sensor_box(top_frame, "☔ Rain Status", 1, 1)
        self.status_label = self.create_sensor_box(top_frame, "📡 Connection", 1, 2)
        
        # Graph frame
        graph_frame = tk.Frame(self.root, bg='#1e1e1e')
        graph_frame.pack(fill='both', expand=True, padx=20, pady=10)
        
        self.fig = Figure(figsize=(12, 6), facecolor='#1e1e1e')
        self.canvas = FigureCanvasTkAgg(self.fig, master=graph_frame)
        self.canvas.get_tk_widget().pack(fill='both', expand=True)
        
    def create_sensor_box(self, parent, title, row, col):
        frame = tk.Frame(parent, bg="#2d2d2d", relief='raised', borderwidth=2)
        frame.grid(row=row, column=col, padx=10, pady=10, sticky='nsew')
        parent.grid_columnconfigure(col, weight=1)
        
        title_lbl = tk.Label(frame, text=title, font=('Arial', 12, 'bold'),
                            bg='#2d2d2d', fg='#888888')
        title_lbl.pack(pady=(10, 5))
        
        value_lbl = tk.Label(frame, text="--", font=('Arial', 24, 'bold'),
                           bg='#2d2d2d', fg='#00ff00')
        value_lbl.pack(pady=(5, 10))
        
        return value_lbl
    
    def setup_plots(self):
        # Create subplots
        self.ax1 = self.fig.add_subplot(2, 2, 1, facecolor='#2d2d2d')
        self.ax2 = self.fig.add_subplot(2, 2, 2, facecolor='#2d2d2d')
        self.ax3 = self.fig.add_subplot(2, 2, 3, facecolor='#2d2d2d')
        self.ax4 = self.fig.add_subplot(2, 2, 4, facecolor='#2d2d2d')
        
        for ax in [self.ax1, self.ax2, self.ax3, self.ax4]:
            ax.tick_params(colors='white')
            ax.spines['bottom'].set_color('white')
            ax.spines['top'].set_color('white')
            ax.spines['left'].set_color('white')
            ax.spines['right'].set_color('white')
            ax.xaxis.label.set_color('white')
            ax.yaxis.label.set_color('white')
            ax.title.set_color('white')
        
        self.fig.tight_layout(pad=3.0)
        
    def update_display(self):
        # Update current value labels
        self.temp_label.config(
            text=f"{self.data.current_temp_c:.1f}°C\n{self.data.current_temp_f:.1f}°F"
        )
        self.humidity_label.config(text=f"{self.data.current_humidity:.1f}%")
        self.heat_index_label.config(
            text=f"{self.data.current_heat_index_c:.1f}°C\n{self.data.current_heat_index_f:.1f}°F"
        )
        self.moisture_label.config(text=f"{self.data.current_moisture}%")
        
        # Rain status with color
        if self.data.current_rain:
            self.rain_label.config(text="DETECTED", fg='#ff4444')
        else:
            self.rain_label.config(text="NO RAIN", fg='#00ff00')
        
        # Connection status
        if self.fetcher.connected:
            self.status_label.config(text="CONNECTED", fg='#00ff00')
        else:
            error_text = f"DISCONNECTED\n{self.fetcher.last_error}" if self.fetcher.last_error else "DISCONNECTED"
            self.status_label.config(text=error_text, fg='#ff4444', font=('Arial', 18, 'bold'))
        
        # Update graphs
        if len(self.data.time_data) > 0:
            times = list(self.data.time_data)
            
            # Temperature plot
            self.ax1.clear()
            self.ax1.plot(times, list(self.data.temp_c), 'r-', linewidth=2, label='Temperature')
            self.ax1.set_title('Temperature (°C)', fontsize=12, fontweight='bold', color='white')
            self.ax1.set_ylabel('Temperature (°C)', color='white')
            self.ax1.grid(True, alpha=0.3, color='white')
            self.ax1.set_facecolor('#2d2d2d')
            
            # Humidity plot
            self.ax2.clear()
            self.ax2.plot(times, list(self.data.humidity), 'b-', linewidth=2, label='Humidity')
            self.ax2.set_title('Humidity (%)', fontsize=12, fontweight='bold', color='white')
            self.ax2.set_ylabel('Humidity (%)', color='white')
            self.ax2.grid(True, alpha=0.3, color='white')
            self.ax2.set_facecolor('#2d2d2d')
            
            # Heat Index plot
            self.ax3.clear()
            self.ax3.plot(times, list(self.data.heat_index_c), 'orange', linewidth=2, label='Heat Index')
            self.ax3.set_title('Heat Index (°C)', fontsize=12, fontweight='bold', color='white')
            self.ax3.set_ylabel('Heat Index (°C)', color='white')
            self.ax3.grid(True, alpha=0.3, color='white')
            self.ax3.set_facecolor('#2d2d2d')
            
            # Soil Moisture plot
            self.ax4.clear()
            self.ax4.plot(times, list(self.data.moisture), 'g-', linewidth=2, label='Soil Moisture')
            self.ax4.set_title('Soil Moisture (%)', fontsize=12, fontweight='bold', color='white')
            self.ax4.set_ylabel('Moisture (%)', color='white')
            self.ax4.grid(True, alpha=0.3, color='white')
            self.ax4.set_facecolor('#2d2d2d')
            
            self.canvas.draw()
        
        # Schedule next update
        self.root.after(UPDATE_INTERVAL, self.update_display)

# === MAIN APPLICATION ===
if __name__ == "__main__":
    print("=" * 60)
    print("🌡️  NodeMCU WiFi Sensor Dashboard")
    print("=" * 60)
    print(f"📡 Target IP: {NODEMCU_IP}:{PORT}")
    print(f"🔄 Update Interval: {UPDATE_INTERVAL}ms")
    print(f"📊 Max Data Points: {MAX_DATA_POINTS}")
    print("=" * 60)
    print("\n⚠️  Make sure to update NODEMCU_IP with your device's IP address!")
    print("    You can find it in the Arduino Serial Monitor after uploading.\n")
    
    # Create data object
    sensor_data = SensorData()
    
    # Start WiFi data fetcher thread
    wifi_fetcher = WiFiDataFetcher(NODEMCU_IP, PORT, sensor_data)
    wifi_fetcher.start()
    
    # Give the fetcher a moment to try connecting
    time.sleep(1)
    
    # Create GUI
    root = tk.Tk()
    dashboard = SensorDashboard(root, sensor_data, wifi_fetcher)
    
    # Start display updates
    root.after(1000, dashboard.update_display)
    
    print("✅ Dashboard started. Close the window to exit.\n")
    
    # Run application
    try:
        root.mainloop()
    except KeyboardInterrupt:
        print("\n👋 Exiting...")
    finally:
        wifi_fetcher.stop()
        print("✅ Dashboard closed successfully.")