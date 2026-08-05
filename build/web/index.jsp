<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Medical AI Demo</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #74ebd5, #9face6);
            height: 100vh;
            margin: 0;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .card {
            background: white;
            padding: 30px;
            width: 400px;
            border-radius: 12px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.15);
            text-align: center;
        }

        h1 {
            color: #2c3e50;
            margin-bottom: 10px;
        }

        p {
            color: #555;
            font-size: 14px;
        }

        input[type="file"] {
            margin-top: 15px;
        }

        button {
            margin-top: 20px;
            padding: 12px;
            width: 100%;
            border: none;
            border-radius: 6px;
            background-color: #3498db;
            color: white;
            font-size: 16px;
            cursor: pointer;
        }

        button:hover {
            background-color: #2980b9;
        }

        .disclaimer {
            margin-top: 15px;
            font-size: 11px;
            color: #999;
        }

        /* Image preview */
        #preview {
            margin-top: 15px;
            max-width: 100%;
            border-radius: 8px;
            border: 1px solid #ddd;
            display: none;
        }

        /* Temporary confidence bar */
        .confidence-bar-container {
            width: 100%;
            background-color: #ecf0f1;
            border-radius: 5px;
            margin-top: 8px;
            display: none;
        }

        .confidence-bar {
            height: 12px;
            border-radius: 5px;
            background-color: #2ecc71;
            width: 0%;
            transition: width 0.5s;
        }
    </style>
</head>

<body>

<div class="card">
    <h1>Medical AI</h1>
    <p>Upload an image of a skin condition for analysis</p>

    <form action="PredictServlet" method="post" enctype="multipart/form-data" id="uploadForm">
        <input type="file" name="image" id="imageInput" required />
        <button type="submit">Analyze Image</button>
    </form>

    <img id="preview" alt="Image Preview" />
    <div class="confidence-bar-container">
        <div class="confidence-bar" id="confidenceBar"></div>
    </div>

    <p class="disclaimer">
        This tool does not replace a medical professional.
    </p>
</div>

<script>
    const imageInput = document.getElementById('imageInput');
    const preview = document.getElementById('preview');
    const confidenceContainer = document.querySelector('.confidence-bar-container');
    const confidenceBar = document.getElementById('confidenceBar');

    imageInput.addEventListener('change', function() {
        const file = this.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = function(e) {
                preview.src = e.target.result;
                preview.style.display = 'block';

                // Show temporary confidence bar
                confidenceContainer.style.display = 'block';
                const tempConfidence = 50 + Math.floor(Math.random() * 40); // 50-90%
                confidenceBar.style.width = tempConfidence + '%';
            }
            reader.readAsDataURL(file);
        } else {
            preview.style.display = 'none';
            confidenceContainer.style.display = 'none';
        }
    });
</script>

</body>
</html>
