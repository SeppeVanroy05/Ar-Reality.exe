using System;
using System.Collections;
using System.Text.RegularExpressions;
using UnityEngine;
using UnityEngine.Scripting;

// Naam van dit GameObject moet RealityBridge zijn: Flutter stuurt er berichten naartoe.
[Preserve]
public class RealityBridge : MonoBehaviour
{
    public GlitchMission[] missions;
    public bool trainingMode;
    public bool Ready { get; set; }
    public string StartupError { get; set; }
    public GlitchMission ActiveMission { get; private set; }
    public int PreviousDuration { get; private set; } = -1;
    private string sessionId;
    private ResultMessage pendingRepair;
    private Coroutine savingRepair;

    [Serializable] private class StartRequest
    {
        public string type;
        public int version;
        public string glitchId;
        public string sessionId;
        public int previousDuration = -1;
    }
    [Serializable] private class ResultMessage
    {
        public string type = "completed";
        public int version = 1;
        public string glitchId;
        public string sessionId;
        public int steps;
        public int durationSeconds;
    }
    [Serializable] private class ErrorMessage
    {
        public string type = "error";
        public string message;
    }
    [Serializable] private class SaveRequest
    {
        public int version;
        public string glitchId;
        public string sessionId;
        public string projectId;
        public string uid;
        public string idToken;
    }
    [Serializable] private class SaveResponse
    {
        public string type;
        public int version = 1;
        public string glitchId;
        public string sessionId;
        public bool newRepair;
    }

    private void Awake()
    {
        foreach (var mission in missions)
        {
            mission.Completed += OnCompleted;
            mission.Stop();
        }
        if (trainingMode) Ready = true;
    }

    private void Start()
    {
        if (trainingMode) StartTraining(0);
    }

    [Preserve]
    public void Ping(string unused)
    {
        if (!string.IsNullOrEmpty(StartupError))
            Send(JsonUtility.ToJson(new ErrorMessage { message = StartupError }));
        else if (Ready) Send("{\"type\":\"ready\",\"version\":1}");
    }

    [Preserve]
    public void BeginMission(string json)
    {
        if (!Ready || trainingMode) return;
        try
        {
            var request = JsonUtility.FromJson<StartRequest>(json);
            if (request == null || request.type != "start" || request.version != 1 ||
                string.IsNullOrEmpty(request.sessionId)) return;
            foreach (var mission in missions)
            {
                if (mission.glitchId != request.glitchId) continue;
                EndMission("");
                sessionId = request.sessionId;
                PreviousDuration = Mathf.Clamp(request.previousDuration, -1, 86400);
                ActiveMission = mission;
                mission.Begin();
                return;
            }
        }
        catch (ArgumentException) { Debug.LogWarning("Ongeldig startbericht van Flutter."); }
    }

    [Preserve]
    public void EndMission(string unused)
    {
        if (savingRepair != null) StopCoroutine(savingRepair);
        savingRepair = null;
        pendingRepair = null;
        PreviousDuration = -1;
        if (ActiveMission != null) ActiveMission.Stop();
        ActiveMission = null;
        sessionId = null;
    }

    public void StartTraining(int index)
    {
        if (!trainingMode || index < 0 || index >= missions.Length) return;
        EndMission("");
        ActiveMission = missions[index];
        // Oefenmodus in Unity gebruikt een vast vlak in plaats van een camerabeeld.
        ActiveMission.SetTracked(true);
        ActiveMission.Begin();
    }

    private void OnCompleted(GlitchMission mission)
    {
        if (trainingMode) { Debug.Log("Oefenmissie voltooid: " + mission.glitchId); return; }
        if (mission != ActiveMission || string.IsNullOrEmpty(sessionId)) return;
        pendingRepair = new ResultMessage {
            glitchId = mission.glitchId, sessionId = sessionId,
            steps = mission.Steps,
            durationSeconds = Mathf.Clamp(Mathf.FloorToInt(mission.ElapsedSeconds), 0, 86400)
        };
        Send(JsonUtility.ToJson(pendingRepair));
    }

    [Preserve]
    public void SaveRepair(string json)
    {
        if (pendingRepair == null || savingRepair != null) return;
        SaveRequest request;
        try { request = JsonUtility.FromJson<SaveRequest>(json); }
        catch (ArgumentException) { return; }
        if (request == null || request.version != 1 ||
            request.sessionId != pendingRepair.sessionId ||
            request.glitchId != pendingRepair.glitchId ||
            !Regex.IsMatch(request.projectId ?? "", "^[a-z0-9-]{6,30}$") ||
            !Regex.IsMatch(request.uid ?? "", "^[A-Za-z0-9_-]{1,128}$") ||
            string.IsNullOrWhiteSpace(request.idToken)) return;

        savingRepair = StartCoroutine(CommitRepair(request));
    }

    private IEnumerator CommitRepair(SaveRequest request)
    {
        bool? created = null;
        yield return FirestoreRest.SaveRepair(request.projectId, request.uid, pendingRepair.glitchId,
            pendingRepair.durationSeconds, request.idToken, value => created = value);
        savingRepair = null;
        var response = new SaveResponse
        {
            type = created.HasValue ? "saved" : "saveError",
            sessionId = pendingRepair.sessionId,
            glitchId = pendingRepair.glitchId,
            newRepair = created.GetValueOrDefault()
        };
        if (created.HasValue) pendingRepair = null;
        Send(JsonUtility.ToJson(response));
    }

    private void Send(string message)
    {
        if (Application.isEditor) Debug.Log("Unity > Flutter: " + message);
        else SendToFlutter.Send(message);
    }

    private void OnDestroy()
    {
        foreach (var mission in missions)
            if (mission != null) mission.Completed -= OnCompleted;
    }
}
