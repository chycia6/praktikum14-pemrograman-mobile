<?php
if ($action === 'comments') {
    if ($method === 'GET') {
        article($db, $id);
        $u = currentUser($db, true);
        $uid = (int) ($u['id'] ?? 0);
        try {
            $rows = query(
                $db,
                'SELECT m.*, u.name,
                 (SELECT COUNT(*) FROM comment_likes cl WHERE cl.comment_id=m.id) AS likes,
                 EXISTS(SELECT 1 FROM comment_likes cl WHERE cl.comment_id=m.id AND cl.user_id=?) AS liked
                 FROM comments m JOIN users u ON m.user_id=u.id
                 WHERE article_id=? ORDER BY m.id DESC',
                [$uid, $id]
            )->fetchAll();
            foreach ($rows as &$row) {
                $row['likes'] = (int) $row['likes'];
                $row['liked'] = (bool) $row['liked'];
            }
            unset($row);
        } catch (PDOException $e) {
            if (($e->errorInfo[1] ?? 0) != 1146)
                throw $e;
            // Fallback bila tabel comment_likes belum dibuat di database lokal.
            $rows = query($db, 'SELECT m.*, u.name FROM comments m JOIN users u ON m.user_id=u.id WHERE article_id=? ORDER BY m.id DESC', [$id])->fetchAll();
            foreach ($rows as &$row) {
                $row['likes'] = 0;
                $row['liked'] = false;
            }
            unset($row);
        }
        reply(200, ['data' => $rows]);
    }
    if ($method === 'POST') {
        $u = requireRole($db, 'member');
        article($db, $id);
        $b = input();
        $text = field($b, 'comment');
        if (mb_strlen($text) < 1 || mb_strlen($text) > 1000)
            reply(422, ['message' => 'Komentar 1–1000 karakter']);

        $parentId = isset($b['parent_id']) ? (int) $b['parent_id'] : null;
        try {
            if ($parentId !== null && $parentId > 0) {
                $parent = query($db, 'SELECT id, parent_id FROM comments WHERE id=? AND article_id=?', [$parentId, $id])->fetch();
                if (!$parent)
                    reply(404, ['message' => 'Komentar yang dibalas tidak ditemukan']);
                $parentId = $parent['parent_id'] ? (int) $parent['parent_id'] : (int) $parent['id'];
            } else {
                $parentId = null;
            }
            query($db, 'INSERT INTO comments(user_id,article_id,parent_id,comment) VALUES(?,?,?,?)', [$u['id'], $id, $parentId, $text]);
        } catch (PDOException $e) {
            if (($e->errorInfo[1] ?? 0) != 1054)
                throw $e;
            if ($parentId !== null && $parentId > 0)
                reply(500, ['message' => 'Kolom parent_id belum dibuat pada tabel comments.']);
            query($db, 'INSERT INTO comments(user_id,article_id,comment) VALUES(?,?,?)', [$u['id'], $id, $text]);
        }
        reply(201, ['message' => $parentId ? 'Balasan dikirim' : 'Komentar dikirim']);
    }
    if ($method === 'DELETE') {
        // ID di sini adalah ID komentar, bukan ID artikel.
        $u = currentUser($db);
        $m = query($db, 'SELECT user_id FROM comments WHERE id=?', [$id])->fetch();
        if (!$m)
            reply(404, ['message' => 'Komentar tidak ditemukan']);
        if ($u['role'] !== 'admin' && (int) $u['id'] !== (int) $m['user_id'])
            reply(403, ['message' => 'Bukan komentar Anda']);
        query($db, 'DELETE FROM comments WHERE id=?', [$id]);
        reply(200, ['message' => 'Komentar dihapus']);
    }
}
if ($action === 'comment_likes' && $method === 'PUT') {
    $u = requireRole($db, 'member');
    if (!query($db, 'SELECT id FROM comments WHERE id=?', [$id])->fetch())
        reply(404, ['message' => 'Komentar tidak ditemukan']);
    $b = input();
    if (!array_key_exists('liked', $b) || !is_bool($b['liked']))
        reply(422, ['message' => 'Status like tidak valid']);
    try {
        if ($b['liked'])
            query($db, 'INSERT IGNORE INTO comment_likes(user_id,comment_id) VALUES(?,?)', [$u['id'], $id]);
        else
            query($db, 'DELETE FROM comment_likes WHERE user_id=? AND comment_id=?', [$u['id'], $id]);
        $likes = (int) query($db, 'SELECT COUNT(*) FROM comment_likes WHERE comment_id=?', [$id])->fetchColumn();
    } catch (PDOException $e) {
        if (($e->errorInfo[1] ?? 0) == 1146)
            reply(500, ['message' => 'Tabel comment_likes belum dibuat di database MySQL.']);
        throw $e;
    }
    reply(200, ['message' => $b['liked'] ? 'Komentar disukai' : 'Like komentar dibatalkan', 'likes' => $likes, 'liked' => $b['liked']]);
}
if ($action === 'reactions' && $method === 'PUT') {
    $u = requireRole($db, 'member');
    article($db, $id);
    $type = field(input(), 'reaction_type');
    if (!in_array($type, ['like', 'dislike', 'none'], true))
        reply(422, ['message' => 'Reaksi tidak valid']);
    if ($type === 'none')
        query($db, 'DELETE FROM reactions WHERE user_id=? AND article_id=?', [$u['id'], $id]);
    else
        query($db, 'INSERT INTO reactions(user_id,article_id,reaction_type) VALUES(?,?,?) ON DUPLICATE KEY UPDATE reaction_type=?', [$u['id'], $id, $type, $type]);
    reply(200, ['message' => 'Reaksi diperbarui']);
}
if ($action === 'bookmarks') {
    $u = requireRole($db, 'member');
    if ($method === 'GET')
        reply(200, ['data' => query($db, articleSelect() . ' JOIN bookmarks b ON b.article_id=a.id WHERE b.user_id=? ORDER BY a.id DESC', [$u['id']])->fetchAll()]);
    article($db, $id);
    if ($method === 'PUT') {
        query($db, 'INSERT IGNORE INTO bookmarks(user_id,article_id) VALUES(?,?)', [$u['id'], $id]);
        reply(200, ['message' => 'Berita disimpan']);
    }
    if ($method === 'DELETE') {
        query($db, 'DELETE FROM bookmarks WHERE user_id=? AND article_id=?', [$u['id'], $id]);
        reply(200, ['message' => 'Bookmark dihapus']);
    }
}