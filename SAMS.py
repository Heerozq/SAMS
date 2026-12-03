import serial
import time
import tkinter as tk
from tkinter import ttk
from matplotlib.figure import Figure
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
from matplotlib.animation import FuncAnimation
from collections import deque
import threading

# === CONFIGURATION ===
PORT = 'COM4'
BAUD_RATE = 115200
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

# === SERIAL READING THREAD ===
class SerialReader(threading.Thread):
    def __init__(self, port, baud_rate, data_obj):
        super().__init__(daemon=True)
        self.port = port
        self.baud_rate = baud_rate
        self.data = data_obj
        self.running = True
        self.connected = False
        
    def run(self):
        try:
            ser = serial.Serial(self.port, self.baud_rate, timeout=1)
            time.sleep(2)
            self.connected = True
            print(f"✅ Connected to {self.port}")
            
            while self.running:
                if ser.in_waiting > 0:
                    line = ser.readline().decode('utf-8', errors='ignore').strip()
                    if line:
                        try:
                            values = line.split(',')
                            if len(values) == 7:
                                humidity = float(values[0])
                                temp_c = float(values[1])
                                temp_f = float(values[2])
                                heat_index_c = float(values[3])
                                heat_index_f = float(values[4])
                                moisture = int(values[5])
                                rain = int(values[6])
                                
                                self.data.add_data(temp_c, temp_f, humidity, 
                                                 heat_index_c, heat_index_f, 
                                                 moisture, rain == 1)
                        except ValueError as e:
                            print(f"Parse error: {e}")
            ser.close()
        except Exception as e:
            print(f"❌ Serial connection error: {e}")
            self.connected = False
    
    def stop(self):
        self.running = False

# === GUI APPLICATION ===
class SensorDashboard:
    def __init__(self, root, data_obj):
        self.root = root
        self.data = data_obj
        self.root.title("🌡️ NodeMCU Sensor Dashboard")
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
        title = ttk.Label(self.root, text="🌡️ ENVIRONMENTAL MONITORING SYSTEM", 
                         style='Title.TLabel')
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
        if serial_reader.connected:
            self.status_label.config(text="CONNECTED", fg='#00ff00')
        else:
            self.status_label.config(text="DISCONNECTED", fg='#ff4444')
        
        # Update graphs
        if len(self.data.time_data) > 0:
            times = list(self.data.time_data)
            
            # Temperature plot
            self.ax1.clear()
            self.ax1.plot(times, list(self.data.temp_c), 'r-', linewidth=2, label='Temperature')
            self.ax1.set_title('Temperature (°C)', fontsize=12, fontweight='bold', color = 'white')
            # self.ax1.set_xlabel('Time (s)', color = 'white')
            self.ax1.set_ylabel('Temperature (°C)', color = 'white')
            self.ax1.grid(True, alpha=0.3, color='white')
            self.ax1.set_facecolor('#2d2d2d')
            
            # Humidity plot
            self.ax2.clear()
            self.ax2.plot(times, list(self.data.humidity), 'b-', linewidth=2, label='Humidity')
            self.ax2.set_title('Humidity (%)', fontsize=12, fontweight='bold', color = 'white')
            # self.ax2.set_xlabel('Time (s)', color = 'white')
            self.ax2.set_ylabel('Humidity (%)', color = 'white')
            self.ax2.grid(True, alpha=0.3, color='white')
            self.ax2.set_facecolor('#2d2d2d')
            
            # Heat Index plot
            self.ax3.clear()
            self.ax3.plot(times, list(self.data.heat_index_c), 'orange', linewidth=2, label='Heat Index')
            self.ax3.set_title('Heat Index (°C)', fontsize=12, fontweight='bold', color='white')
            # self.ax3.set_xlabel('Time (s)', color='white')
            self.ax3.set_ylabel('Heat Index (°C)', color='white')
            self.ax3.grid(True, alpha=0.3, color='white')
            self.ax3.set_facecolor('#2d2d2d')
            
            # Soil Moisture plot
            self.ax4.clear()
            self.ax4.plot(times, list(self.data.moisture), 'g-', linewidth=2, label='Soil Moisture')
            self.ax4.set_title('Soil Moisture (%)', fontsize=12, fontweight='bold', color = 'white')
            # self.ax4.set_xlabel('Time (s)', color = 'white')
            self.ax4.set_ylabel('Moisture (%)', color='white')
            self.ax4.grid(True, alpha=0.3, color='white')
            self.ax4.set_facecolor('#2d2d2d')
            
            self.canvas.draw()
        
        # Schedule next update
        self.root.after(1000, self.update_display)

# === MAIN APPLICATION ===
if __name__ == "__main__":
    # Create data object
    sensor_data = SensorData()
    
    # Start serial reader thread
    serial_reader = SerialReader(PORT, BAUD_RATE, sensor_data)
    serial_reader.start()
    
    # Create GUI
    root = tk.Tk()
    dashboard = SensorDashboard(root, sensor_data)
    
    # Start display updates
    root.after(1000, dashboard.update_display)
    
    # Run application
    try:
        root.mainloop()
    except KeyboardInterrupt:
        print("\n👋 Exiting...")
    finally:
        serial_reader.stop()