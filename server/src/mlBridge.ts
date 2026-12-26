import { execFile } from "child_process";
import path from "path";
import { promisify } from "util";
import {
  ALL_DESTINATIONS,
  MonthCode,
  REPO_ROOT,
  rainForMonth,
  scoreForMonth,
  tempForMonth,
} from "./data.js";

const execFileAsync = promisify(execFile);

export interface PredictResponse {
  district: string;
  state: string;
  terrainType: string;
  month: MonthCode;
  avgTempC: number;
  avgRainfallMm: number;
  suitabilityScore: number;
  label: string;
  source: "python-sklearn" | "cached-model";
}

export async function runPythonPredict(params: {
  destinationId?: string;
  district?: string;
  month: MonthCode;
  features?: {
    terrainType?: string;
    avgTempC?: number;
    minTempC?: number;
    maxTempC?: number;
    avgRainfallMm?: number;
    rainyDaysRatio?: number;
    avgWindKmh?: number;
  };
}): Promise<PredictResponse> {
  const pythonBin = process.env.PYTHON_BIN || "python";
  const bridgeScript = path.join(REPO_ROOT, "ml_pipeline", "predict_bridge.py");

  if (params.features) {
    try {
      const { stdout } = await execFileAsync(
        pythonBin,
        [bridgeScript, "--features-json", JSON.stringify(params.features)],
        { timeout: 5000 }
      );
      const parsed = JSON.parse(stdout) as {
        suitabilityScore: number;
        label: string;
      };
      return {
        district: params.district || "Custom",
        state: "India",
        terrainType: params.features.terrainType || "plains",
        month: params.month,
        avgTempC: Number(params.features.avgTempC ?? 22),
        avgRainfallMm: Number(params.features.avgRainfallMm ?? 20),
        suitabilityScore: parsed.suitabilityScore,
        label: parsed.label,
        source: "python-sklearn",
      };
    } catch {
    }
  }

  const targetId = params.destinationId || params.district || "manali";
  const dest =
    ALL_DESTINATIONS.find(
      (d) =>
        d.id === targetId ||
        d.name.toLowerCase() === targetId.toLowerCase()
    ) || ALL_DESTINATIONS[0];

  if (dest.isDistrict) {
    try {
      const { stdout } = await execFileAsync(
        pythonBin,
        [bridgeScript, "--district", dest.id, "--month", params.month],
        { timeout: 5000 }
      );
      const parsed = JSON.parse(stdout) as PredictResponse;
      if (typeof parsed.suitabilityScore === "number") {
        return { ...parsed, source: "python-sklearn" };
      }
    } catch {
    }
  }

  const score = scoreForMonth(dest, params.month);
  const label =
    dest.monthlyLabels[params.month] ||
    (score >= 84 ? "Ideal" : score >= 74 ? "Good" : "Moderate");
  return {
    district: dest.name,
    state: dest.state,
    terrainType: dest.terrainType || "curated",
    month: params.month,
    avgTempC: tempForMonth(dest, params.month),
    avgRainfallMm: rainForMonth(dest, params.month),
    suitabilityScore: score,
    label,
    source: "cached-model",
  };
}
