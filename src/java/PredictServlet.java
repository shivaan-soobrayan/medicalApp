import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.*;
import java.net.*;
import java.util.Base64;

@WebServlet("/PredictServlet")
@MultipartConfig
public class PredictServlet extends HttpServlet {

    private static final String HF_TOKEN = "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";
    private static final String MODEL_URL = "https://api-inference.huggingface.co/models/oiiu/skin-disease-classification";

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Part filePart = request.getPart("image");
        String fileName = filePart.getSubmittedFileName();
        String contentType = filePart.getContentType();

        // Only JPEG or PNG
        if (!contentType.equals("image/jpeg") && !contentType.equals("image/png")) {
            request.setAttribute("prediction", "Invalid file type. Please upload JPEG or PNG.");
            request.setAttribute("imagePath", "https://via.placeholder.com/300");
            RequestDispatcher rd = request.getRequestDispatcher("result.jsp");
            rd.forward(request, response);
            return;
        }

        // Save uploaded file
        String uploadsDir = getServletContext().getRealPath("/uploads");
        File uploadFolder = new File(uploadsDir);
        if (!uploadFolder.exists()) uploadFolder.mkdirs();

        String newFileName = System.currentTimeMillis() + "_" + fileName;
        File file = new File(uploadFolder, newFileName);
        filePart.write(file.getAbsolutePath());

        // Call Hugging Face API with retry
        String prediction;
        try {
            prediction = getPredictionWithRetry(file, 2); // retry 2 times
        } catch (Exception e) {
            e.printStackTrace();
            prediction = "Error: Unable to get AI prediction. Try again later.";
        }

        request.setAttribute("prediction", prediction);
        request.setAttribute("imagePath", "uploads/" + newFileName);

        RequestDispatcher rd = request.getRequestDispatcher("result.jsp");
        rd.forward(request, response);
    }

    // Retry mechanism
    private String getPredictionWithRetry(File file, int retries) throws IOException {
        for (int i = 0; i < retries; i++) {
            String result = callHuggingFaceAPI(file);
            if (!result.toLowerCase().contains("model is loading")) {
                return result;
            }
            // Wait 3 seconds before retry
            try {
                Thread.sleep(3000);
            } catch (InterruptedException e) {
                // ignore
            }
        }
        // Return last result if still loading
        return "Model is still loading, please try again in a few seconds. – Confidence: 0%";
    }

    // Call Hugging Face API
    private String callHuggingFaceAPI(File file) throws IOException {
        URL url = new URL(MODEL_URL);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Authorization", "Bearer " + HF_TOKEN);
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setDoOutput(true);

        // Convert file to Base64
        FileInputStream fis = new FileInputStream(file);
        byte[] bytes = fis.readAllBytes();
        fis.close();
        String base64 = Base64.getEncoder().encodeToString(bytes);

        // JSON payload
        String jsonPayload = "{\"inputs\":\"data:image/jpeg;base64," + base64 + "\"}";

        OutputStream os = conn.getOutputStream();
        os.write(jsonPayload.getBytes());
        os.flush();
        os.close();

        // Read API response
        BufferedReader reader;
        if (conn.getResponseCode() == 200) {
            reader = new BufferedReader(new InputStreamReader(conn.getInputStream()));
        } else {
            reader = new BufferedReader(new InputStreamReader(conn.getErrorStream()));
        }

        StringBuilder sb = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) sb.append(line);
        reader.close();

        String json = sb.toString();

        // Manual JSON parsing
        String label = "Unknown";
        double score = 0.0;

        if (json.contains("\"error\"")) {
            label = "Model is loading, please try again in a few seconds.";
            score = 0.0;
        } else {
            try {
                int lStart = json.indexOf("\"label\":\"") + 9;
                int lEnd = json.indexOf("\"", lStart);
                label = json.substring(lStart, lEnd);

                int sStart = json.indexOf("\"score\":") + 8;
                int sEnd = json.indexOf(",", sStart);
                if (sEnd == -1) sEnd = json.indexOf("}", sStart);
                score = Double.parseDouble(json.substring(sStart, sEnd));
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return label + " – Confidence: " + (int)(score * 100) + "%";
    }

    static class JSONObject {

        public JSONObject() {
        }
    }
}
