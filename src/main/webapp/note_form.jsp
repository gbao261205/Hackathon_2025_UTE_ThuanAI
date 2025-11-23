<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>${empty note ? 'Tạo Ghi Chú Mới' : 'Chỉnh Sửa Ghi Chú'}</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <style>
        :root {
            --primary-color: #667eea;
            --primary-dark: #5568d3;
            --background: #f8f9fa;
            --card-bg: #ffffff;
            --text-primary: #1a202c;
            --text-secondary: #718096;
            --border-color: #e2e8f0;
            --border-radius: 16px;
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: var(--background);
            color: var(--text-primary);
            margin: 0;
        }
        .page-container {
            padding: 60px 40px;
            max-width: 900px;
            margin: 0 auto;
        }
        .form-container {
            background: var(--card-bg);
            padding: 40px;
            border-radius: var(--border-radius);
            box-shadow: 0 4px 16px rgba(0,0,0,0.08);
        }
        h1 {
            font-size: 2.5em;
            font-weight: 700;
            margin-bottom: 30px;
        }
        .form-group {
            margin-bottom: 25px;
        }
        label {
            display: block;
            font-weight: 600;
            margin-bottom: 8px;
        }
        input[type="text"], textarea, select {
            width: 100%;
            padding: 14px 18px;
            border: 1px solid var(--border-color);
            border-radius: 10px;
            font-size: 1em;
            transition: var(--transition);
        }
        input[type="text"]:focus, textarea:focus, select:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.2);
        }
        textarea {
            min-height: 300px;
            resize: vertical;
        }
        .form-actions {
            display: flex;
            gap: 15px;
            justify-content: flex-end;
        }
        .btn {
            padding: 12px 24px;
            border-radius: 10px;
            font-weight: 600;
            text-decoration: none;
            border: none;
            cursor: pointer;
            transition: var(--transition);
        }
        .btn-primary {
            background: var(--primary-color);
            color: white;
        }
        .btn-primary:hover {
            background: var(--primary-dark);
        }
        .btn-secondary {
            background: #e2e8f0;
            color: var(--text-primary);
        }
        .btn-secondary:hover {
            background: #cbd5e0;
        }
        /* Style cho gợi ý */
        .suggestion-box {
            border: 1px solid var(--border-color);
            border-radius: 10px;
            background: var(--card-bg);
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
            margin-top: 5px;
            max-height: 250px;
            overflow-y: auto;
            position: absolute; /* Để nó nổi lên trên nội dung khác */
            width: calc(100% - 80px); /* Bằng với chiều rộng của form-container - padding */
            z-index: 1000; /* Đảm bảo nó hiển thị trên cùng */
            display: none; /* Mặc định ẩn */
        }
        .suggestion-item {
            padding: 10px 15px;
            cursor: pointer;
            color: var(--text-primary);
        }
        .suggestion-item:hover {
            background: var(--background);
        }
    </style>
</head>
<body>
<%@ include file="header/navbar.jsp" %>
<div class="page-container">
    <form action="${pageContext.request.contextPath}/student/note/save" method="POST" class="form-container">
        <h1>${empty note ? 'Tạo Ghi Chú Mới' : 'Chỉnh Sửa Ghi Chú'}</h1>

        <c:if test="${not empty note}">
            <input type="hidden" name="id" value="${note.id}">
        </c:if>

        <div class="form-group">
            <label for="tieuDe">Tiêu đề</label>
            <input type="text" id="tieuDe" name="tieuDe"
                   value="<c:out value='${note.tieuDe}'/>"
                   placeholder="Nhập tiêu đề ghi chú...">
        </div>

        <div class="form-group" style="position: relative;"> <%-- Thêm position: relative cho form-group chứa textarea --%>
            <label for="noiDung">Nội dung</label>
            <textarea id="noiDung" name="noiDung" placeholder="Nhập nội dung của bạn ở đây..."><c:out value='${note.noiDung}'/></textarea>
            <div id="suggestionBox" class="suggestion-box"></div>
        </div>

        <!-- NHÓM CHỌN MÔN HỌC (TUỲ CHỌN) -->
        <div class="form-group">
            <label for="course_id">Môn học (tuỳ chọn)</label>
            <select id="course_id" name="course_id">
                <!-- Ghi chú chung, không gán với môn nào -->
                <option value="">
                    -- Ghi chú chung (không gán môn) --
                </option>

                <!-- Duyệt danh sách môn học (courseList do servlet cung cấp) -->
                <c:forEach var="c" items="${courseList}">
                    <option value="${c.id}"
                            <c:if test="${
            (not empty note and note.course_id == c.id)
            or (empty note and selectedCourseId == c.id)
        }">
                                selected
                            </c:if>
                    >
                            ${c.tenLop} (${c.maLop})
                    </option>
                </c:forEach>

            </select>
        </div>

        <div class="form-actions">
            <a href="${pageContext.request.contextPath}/student/notes" class="btn btn-secondary">Hủy</a>
            <button type="submit" class="btn btn-primary">Lưu Ghi Chú</button>
        </div>
    </form>
</div>

<script>
    const noiDungTextarea = document.getElementById('noiDung');
    const suggestionBox = document.getElementById('suggestionBox');
    let ws;

    function connectWebSocket() {
        // Sử dụng window.location.host để lấy host và port hiện tại
        // Sử dụng window.location.protocol để xác định ws hoặc wss
        const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
        const wsUrl = protocol + '//' + window.location.host + '${pageContext.request.contextPath}/syntaxSuggestion';
        ws = new WebSocket(wsUrl);

        ws.onopen = function() {
            console.log('WebSocket connected');
        };

        ws.onmessage = function(event) {
            const suggestion = event.data;
            if (suggestion) {
                suggestionBox.innerHTML = `<div class="suggestion-item">${suggestion}</div>`;
                suggestionBox.style.display = 'block';
                suggestionBox.querySelector('.suggestion-item').onclick = function() {
                    insertSuggestion(suggestion);
                };
            } else {
                suggestionBox.style.display = 'none';
            }
        };

        ws.onclose = function() {
            console.log('WebSocket disconnected, trying to reconnect...');
            setTimeout(connectWebSocket, 3000); // Thử kết nối lại sau 3 giây
        };

        ws.onerror = function(err) {
            console.error('WebSocket error:', err);
            ws.close();
        };
    }

    function insertSuggestion(suggestion) {
        const textarea = noiDungTextarea;
        const cursorPosition = textarea.selectionStart;
        const textBeforeCursor = textarea.value.substring(0, cursorPosition);
        const lastAtIndex = textBeforeCursor.lastIndexOf('@');

        if (lastAtIndex !== -1) {
            const textAfterAt = textBeforeCursor.substring(lastAtIndex);
            // Thay thế phần @command đang gõ dở bằng gợi ý hoàn chỉnh
            textarea.value = textBeforeCursor.substring(0, lastAtIndex) + suggestion + textarea.value.substring(cursorPosition);
            // Đặt con trỏ vào cuối gợi ý đã chèn
            textarea.selectionStart = textarea.selectionEnd = lastAtIndex + suggestion.length;
            textarea.focus();
        }
        suggestionBox.style.display = 'none'; // Ẩn hộp gợi ý sau khi chèn
    }

    noiDungTextarea.addEventListener('input', function() {
        const text = this.value;
        const cursorPosition = this.selectionStart;
        const textBeforeCursor = text.substring(0, cursorPosition);
        const lastAtIndex = textBeforeCursor.lastIndexOf('@');

        if (lastAtIndex !== -1) {
            const textAfterAt = textBeforeCursor.substring(lastAtIndex);
            // Chỉ gửi nếu có vẻ như đang gõ một lệnh @
            if (textAfterAt.length > 0 && ws && ws.readyState === WebSocket.OPEN) {
                ws.send(textAfterAt);
            } else {
                suggestionBox.style.display = 'none';
            }
        } else {
            suggestionBox.style.display = 'none';
        }
    });

    // Ẩn hộp gợi ý khi click ra ngoài
    document.addEventListener('click', function(event) {
        if (!suggestionBox.contains(event.target) && event.target !== noiDungTextarea) {
            suggestionBox.style.display = 'none';
        }
    });

    // Khởi tạo kết nối WebSocket khi DOM đã sẵn sàng
    document.addEventListener('DOMContentLoaded', connectWebSocket);
</script>
</body>
</html>
