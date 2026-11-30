using System;
using System.Collections;
using System.Globalization;
using System.Text;
using Newtonsoft.Json.Linq;
using UnityEngine.Networking;

public static class FirestoreRest
{
    public static IEnumerator SaveRepair(string projectId, string uid, string glitchId,
        int durationSeconds, string idToken, Action<bool?> completed)
    {
        string root = $"projects/{projectId}/databases/(default)/documents";
        string document = $"{root}/users/{uid}/repairs/{glitchId}";
        string url = $"https://firestore.googleapis.com/v1/{root}:commit";
        var body = new JObject
        {
            ["writes"] = new JArray(new JObject
            {
                ["update"] = new JObject
                {
                    ["name"] = document,
                    ["fields"] = new JObject
                    {
                        ["durationSeconds"] = new JObject
                        {
                            ["integerValue"] = durationSeconds.ToString(CultureInfo.InvariantCulture)
                        }
                    }
                },
                ["updateTransforms"] = new JArray(new JObject
                {
                    ["fieldPath"] = "repairedAt",
                    ["setToServerValue"] = "REQUEST_TIME"
                }),
                ["currentDocument"] = new JObject { ["exists"] = false }
            })
        };

        using var request = new UnityWebRequest(url, "POST");
        request.uploadHandler = new UploadHandlerRaw(Encoding.UTF8.GetBytes(body.ToString()));
        request.downloadHandler = new DownloadHandlerBuffer();
        request.timeout = 20;
        request.redirectLimit = 0;
        request.SetRequestHeader("Content-Type", "application/json");
        request.SetRequestHeader("Authorization", "Bearer " + idToken);
        yield return request.SendWebRequest();

        if (request.result == UnityWebRequest.Result.Success)
        {
            completed(true);
            yield break;
        }
        if (request.responseCode == 409)
        {
            string status = null;
            try { status = (string)JObject.Parse(request.downloadHandler.text)["error"]?["status"]; }
            catch (Newtonsoft.Json.JsonException) { }
            if (status == "ALREADY_EXISTS")
            {
                completed(false);
                yield break;
            }
        }
        completed(null);
    }
}
