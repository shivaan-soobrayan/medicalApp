<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String prediction = (String) request.getAttribute("prediction");
    String severityColor = "#2ecc71"; // default green
    int confidence = 80; // default confidence

    if (prediction != null) {
        String lower = prediction.toLowerCase();

        // Determine severity color
        if (lower.contains("moderate")) severityColor = "#f1c40f"; // yellow
        else if (lower.contains("severe") || lower.contains("immediate")) severityColor = "#e74c3c"; // red

        // Extract confidence from prediction string
        try {
            int idx = prediction.indexOf("Confidence:");
            if (idx != -1) {
                String confStr = prediction.substring(idx + 11).replace("%", "").trim();
                confidence = Integer.parseInt(confStr);
            }
        } catch (Exception e) {
            confidence = 80; // fallback
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Analysis Result</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #9face6, #74ebd5);
            height: 100vh;
            margin: 0;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .card {
            background: white;
            padding: 30px;
            width: 450px;
            border-radius: 12px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.15);
            text-align: center;
        }

        h1 {
            color: #2c3e50;
        }

        img {
            max-width: 100%;
            border-radius: 8px;
            margin-top: 15px;
            border: 1px solid #ddd;
        }

        .result {
            margin-top: 20px;
            padding: 15px;
            border-radius: 8px;
            font-size: 18px;
            color: white;
            font-weight: bold;
            background-color: <%= severityColor %>;
        }

        .confidence-bar-container {
            width: 100%;
            background-color: #ecf0f1;
            border-radius: 5px;
            margin-top: 8px;
        }

        .confidence-bar {
            height: 12px;
            border-radius: 5px;
            background-color: <%= severityColor %>;
            width: <%= confidence %>%;
        }

        a {
            display: block;
            margin-top: 20px;
            text-decoration: none;
            color: #3498db;
        }
    </style>
</head>
<body>

<div class="card">
    <h1>Analysis Result</h1>

    <img src="<%= request.getAttribute("imagePath") %>" alt="Uploaded Image" />

    <div class="result">
        <strong>Prediction:</strong> <%= prediction %>
    </div>

    <div class="confidence-bar-container">
        <div class="confidence-bar"></div>
    </div>

    <a href="index.jsp">Analyze another image</a>
</div>

</body>
</html>
