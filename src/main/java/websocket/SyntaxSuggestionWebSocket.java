package websocket;

import jakarta.websocket.*;
import jakarta.websocket.server.ServerEndpoint;

import java.io.IOException;
import java.util.Collections;
import java.util.HashSet;
import java.util.Set;

@ServerEndpoint("/syntaxSuggestion")
public class SyntaxSuggestionWebSocket {

    // Set để lưu trữ tất cả các session đang hoạt động
    private static Set<Session> sessions = Collections.synchronizedSet(new HashSet<>());

    @OnOpen
    public void onOpen(Session session) {
        sessions.add(session);
        System.out.println("WebSocket opened: " + session.getId());
    }

    @OnMessage
    public void onMessage(String message, Session session) throws IOException {
        System.out.println("Message from " + session.getId() + ": " + message);

        // Logic gợi ý cú pháp
        String suggestion = "";
        if (message != null && message.startsWith("@")) {
            String lowerCaseMessage = message.toLowerCase();

            if ("@time".startsWith(lowerCaseMessage)) {
                suggestion = "@time <yyyy-MM-dd HH:mm>";
            } else if ("@deadline".startsWith(lowerCaseMessage)) {
                suggestion = "@deadline <yyyy-MM-dd HH:mm>";
            }
            // Có thể thêm các gợi ý khác ở đây
            // Ví dụ: if ("@tag".startsWith(lowerCaseMessage)) { suggestion = "@tag <tag_name>"; }
        }

        if (!suggestion.isEmpty()) {
            session.getBasicRemote().sendText(suggestion);
        } else {
            // Nếu không có gợi ý phù hợp, gửi một chuỗi rỗng để client ẩn hộp gợi ý
            session.getBasicRemote().sendText("");
        }
    }

    @OnClose
    public void onClose(Session session) {
        sessions.remove(session);
        System.out.println("WebSocket closed: " + session.getId());
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        System.err.println("WebSocket error on session " + session.getId() + ": " + throwable.getMessage());
        throwable.printStackTrace();
    }
}
