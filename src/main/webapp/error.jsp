<%@ page isErrorPage="true" contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Error</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f4f4;
            color: #333;
            text-align: center;
            margin: 0;
            padding: 40px;
        }
        .error-container {
            background: white;
            padding: 40px;
            border-radius: 8px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            display: inline-block;
            max-width: 600px;
        }
        h1 {
            font-size: 3em;
            color: #e74c3c;
            margin: 0;
        }
        h2 {
            font-size: 1.5em;
            color: #2c3e50;
        }
        p {
            font-size: 1.1em;
        }
        .home-link {
            display: inline-block;
            margin-top: 20px;
            padding: 12px 25px;
            background-color: #3498db;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            transition: background-color 0.3s;
        }
        .home-link:hover {
            background-color: #2980b9;
        }
        .error-details {
            margin-top: 20px;
            font-size: 0.9em;
            color: #7f8c8d;
            text-align: left;
        }
    </style>
</head>
<body>
    <div class="error-container">
        <h1>Oops! Something went wrong.</h1>
        <h2>We seem to have hit a snag.</h2>
        <p>We apologize for the inconvenience. Please try again later or return to the homepage.</p>
        
        <a href="${pageContext.request.contextPath}/home.jsp" class="home-link">Go to Homepage</a>

        <div class="error-details">
            <%-- This information is passed from the ErrorController --%>
            <p><strong>Error Code:</strong> ${statusCode}</p>
            <p><strong>Error URI:</strong> ${requestUri}</p>
            <%-- Developer-only comment: shows exception details for debugging --%>
            <%-- 
            Exception Type: ${pageContext.exception}
            Error Message: ${errorMessage}
            --%>
        </div>
    </div>
</body>
</html>
