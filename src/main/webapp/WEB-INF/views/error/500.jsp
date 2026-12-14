<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Something went wrong | ExamPortal</title>
    <link rel="icon" href="${pageContext.request.contextPath}/assets/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/webjars/bootstrap/5.3.8/css/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="error-page">
<main class="container py-5">
    <div class="row justify-content-center">
        <div class="col-md-7 col-lg-6">
            <div class="card text-center">
                <div class="card-body p-4 p-md-5">
                    <p class="display-5 fw-bold text-primary mb-2">500</p>
                    <h1 class="h3">Something went wrong</h1>
                    <p class="text-muted">The request could not be completed. Please try again.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/">Back to home</a>
                </div>
            </div>
        </div>
    </div>
</main>
</body>
</html>
