import 'leaflet/dist/leaflet.css';
import { useEffect } from 'react';
import { CircleMarker, MapContainer, TileLayer, useMap, useMapEvents } from 'react-leaflet';

export interface LatLng {
  latitude: number;
  longitude: number;
}

const DEFAULT_CENTER: LatLng = { latitude: 41.0082, longitude: 28.9784 };

function ClickHandler({ onPick }: { onPick: (value: LatLng) => void }) {
  useMapEvents({
    click(event) {
      onPick({ latitude: Number(event.latlng.lat.toFixed(6)), longitude: Number(event.latlng.lng.toFixed(6)) });
    },
  });
  return null;
}

function Recenter({ position }: { position: LatLng | null }) {
  const map = useMap();
  useEffect(() => {
    if (position) map.setView([position.latitude, position.longitude], Math.max(map.getZoom(), 15));
  }, [map, position]);
  return null;
}

/**
 * OpenStreetMap location picker (no API key). Click the map to set the branch position; the
 * 200 m circle shows the redemption geofence.
 */
export function MapPicker({ value, onChange, height = 320, readOnly = false, geofenceMeters = 200 }: { value: LatLng | null; onChange?: (value: LatLng) => void; height?: number; readOnly?: boolean; geofenceMeters?: number }) {
  const center = value ?? DEFAULT_CENTER;
  return (
    <div style={{ height, borderRadius: 8, overflow: 'hidden', border: '1px solid #d9d9d9' }} data-testid="map-picker">
      <MapContainer center={[center.latitude, center.longitude]} zoom={value ? 15 : 11} style={{ height: '100%', width: '100%' }} scrollWheelZoom>
        <TileLayer attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors' url="https://tile.openstreetmap.org/{z}/{x}/{y}.png" />
        {!readOnly && onChange && <ClickHandler onPick={onChange} />}
        <Recenter position={value} />
        {value && (
          <>
            <CircleMarker center={[value.latitude, value.longitude]} radius={8} pathOptions={{ color: '#1f6f50', fillColor: '#1f6f50', fillOpacity: 0.9 }} />
            <GeofenceCircle position={value} meters={geofenceMeters} />
          </>
        )}
      </MapContainer>
    </div>
  );
}

function GeofenceCircle({ position, meters }: { position: LatLng; meters: number }) {
  const map = useMap();
  useEffect(() => {
    let circle: import('leaflet').Circle | undefined;
    void import('leaflet').then((L) => {
      circle = L.circle([position.latitude, position.longitude], { radius: meters, color: '#c26a1b', weight: 1, fillOpacity: 0.08 }).addTo(map);
    });
    return () => {
      circle?.remove();
    };
  }, [map, position.latitude, position.longitude, meters]);
  return null;
}
