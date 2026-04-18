--
-- PostgreSQL database dump
--

\restrict pTfVEgebRsbt7djSyzD43S2IfVvS4tp631E4tfyqiCa2FieLr5tFQ15XWd2BLeK

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-04-18 19:45:52

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 271 (class 1255 OID 16803)
-- Name: check_login(character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.check_login(p_username character varying, p_password character varying) RETURNS TABLE(id integer, tendangnhap character varying, hoten character varying, congviec character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT t.id, t.tendangnhap, t.hoten, t.congviec 
    FROM public.taikhoan t
    WHERE t.tendangnhap = p_username 
      AND t.matkhau = p_password 
      AND t.trangthai = true 
    LIMIT 1;
END;
$$;


ALTER FUNCTION public.check_login(p_username character varying, p_password character varying) OWNER TO postgres;

--
-- TOC entry 296 (class 1255 OID 16917)
-- Name: copy_taikhoan_quyen(integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.copy_taikhoan_quyen(p_source_id integer, p_target_id integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- 1. Xóa sạch quyền cũ của mục tiêu (để làm mới hoàn toàn)
    DELETE FROM public.taikhoan_nhom WHERE taikhoan_id = p_target_id;
    DELETE FROM public.taikhoan_phongkham WHERE taikhoan_id = p_target_id;
    DELETE FROM public.taikhoan_chucnang WHERE taikhoan_id = p_target_id;

    -- 2. Sao chép Nhóm
    INSERT INTO public.taikhoan_nhom (taikhoan_id, nhom_id)
    SELECT p_target_id, nhom_id FROM public.taikhoan_nhom WHERE taikhoan_id = p_source_id;

    -- 3. Sao chép Vị trí
    INSERT INTO public.taikhoan_phongkham (taikhoan_id, phongkham_id)
    SELECT p_target_id, phongkham_id FROM public.taikhoan_phongkham WHERE taikhoan_id = p_source_id;

    -- 4. Sao chép Chức năng
    INSERT INTO public.taikhoan_chucnang (taikhoan_id, machucnang)
    SELECT p_target_id, machucnang FROM public.taikhoan_chucnang WHERE taikhoan_id = p_source_id;
END;
$$;


ALTER FUNCTION public.copy_taikhoan_quyen(p_source_id integer, p_target_id integer) OWNER TO postgres;

--
-- TOC entry 299 (class 1255 OID 17019)
-- Name: get_all_hoatchat(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_all_hoatchat() RETURNS TABLE(id integer, hoatchat character varying, nhom character varying, dvt character varying, duongdung character varying, hamluong character varying, trangthai boolean, manhom character varying, maduongdung character varying, sl_canhbao_tonkho integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        h.id,
        h.tenhoatchat AS hoatchat,
        n.tennhom AS nhom,
        h.donvitinh AS dvt,
        d.tenduongdung AS duongdung,
        h.hamluong,
        h.trangthai,
        h.manhom,
        h.maduongdung,
        h.sl_canhbao_tonkho
    FROM public.hoatchat h
    LEFT JOIN public.nhomthuoc n ON h.manhom = n.manhom
    LEFT JOIN public.duongdung d ON h.maduongdung = d.maduongdung
    ORDER BY h.id DESC;
END;
$$;


ALTER FUNCTION public.get_all_hoatchat() OWNER TO postgres;

--
-- TOC entry 276 (class 1255 OID 16827)
-- Name: get_all_khoaphong(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_all_khoaphong() RETURNS TABLE(id integer, makhoa character varying, tenkhoa character varying, parent_id integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY SELECT k.id, k.makhoa, k.tenkhoa, k.parent_id FROM public.khoaphong k ORDER BY k.id ASC;
END;
$$;


ALTER FUNCTION public.get_all_khoaphong() OWNER TO postgres;

--
-- TOC entry 273 (class 1255 OID 16819)
-- Name: get_all_nhomnguoidung(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_all_nhomnguoidung() RETURNS TABLE(id integer, manhom character varying, tennhom character varying, trangthai boolean)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT n.id, n.manhom, n.tennhom, n.trangthai 
    FROM public.nhomnguoidung n 
    ORDER BY n.id ASC;
END;
$$;


ALTER FUNCTION public.get_all_nhomnguoidung() OWNER TO postgres;

--
-- TOC entry 277 (class 1255 OID 16843)
-- Name: get_all_phongkham(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_all_phongkham() RETURNS TABLE(id integer, maphongkham character varying, tenphongkham character varying, khoaphong_id integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT p.id, p.maphongkham, p.tenphongkham, p.khoaphong_id 
    FROM public.phongkham p 
    ORDER BY p.id ASC;
END;
$$;


ALTER FUNCTION public.get_all_phongkham() OWNER TO postgres;

--
-- TOC entry 275 (class 1255 OID 16826)
-- Name: get_all_taikhoan(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_all_taikhoan() RETURNS TABLE(id integer, tendangnhap character varying, hoten character varying, congviec character varying, trangthai boolean, nhom_id integer, khoaphong_id integer)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        t.id, 
        t.tendangnhap, 
        t.hoten, 
        t.congviec, 
        t.trangthai, 
        t.nhom_id, 
        t.khoaphong_id 
    FROM public.taikhoan t
    ORDER BY t.id ASC;
END;
$$;


ALTER FUNCTION public.get_all_taikhoan() OWNER TO postgres;

--
-- TOC entry 260 (class 1255 OID 16671)
-- Name: get_dantoc(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_dantoc() RETURNS TABLE(id integer, madantoc character varying, tendantoc character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT 
        d.id, 
        d.madantoc, 
        d.tendantoc
    FROM public.dantoc d
    ORDER BY d.id ASC; -- Sắp xếp theo ID tăng dần để list hiển thị gọn gàng
END;
$$;


ALTER FUNCTION public.get_dantoc() OWNER TO postgres;

--
-- TOC entry 267 (class 1255 OID 16731)
-- Name: get_diachi_daydu(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_diachi_daydu() RETURNS TABLE(maxa character varying, diachidaydu text)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        x.maxa, 
        (x.tenxa || ', ' || q.tenquan || ', ' || t.tentinh)::text AS diachidaydu
    FROM public.xaphuong x
    JOIN public.quanhuyen q ON x.maquan = q.maquan
    JOIN public.tinhthanh t ON q.matinh = t.matinh
    ORDER BY t.tentinh, q.tenquan, x.tenxa;
END;
$$;


ALTER FUNCTION public.get_diachi_daydu() OWNER TO postgres;

--
-- TOC entry 261 (class 1255 OID 16672)
-- Name: get_nghenghiep(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_nghenghiep() RETURNS TABLE(id integer, manghenghiep character varying, tennghenghiep character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT 
        n.id, 
        n.manghenghiep, 
        n.tennghenghiep
    FROM public.nghenghiep n
    ORDER BY n.id ASC;
END;
$$;


ALTER FUNCTION public.get_nghenghiep() OWNER TO postgres;

--
-- TOC entry 268 (class 1255 OID 16896)
-- Name: get_phanquyen_chucnang(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_phanquyen_chucnang(p_taikhoan_id integer) RETURNS TABLE(machucnang character varying, tenchucnang character varying, is_checked boolean)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        c.machucnang, 
        c.tenchucnang,
        CASE WHEN tc.taikhoan_id IS NOT NULL THEN true ELSE false END as is_checked
    FROM public.chucnang c
    LEFT JOIN public.taikhoan_chucnang tc 
        ON c.machucnang = tc.machucnang AND tc.taikhoan_id = p_taikhoan_id
    ORDER BY c.machucnang ASC;
END;
$$;


ALTER FUNCTION public.get_phanquyen_chucnang(p_taikhoan_id integer) OWNER TO postgres;

--
-- TOC entry 291 (class 1255 OID 16915)
-- Name: get_phanquyen_nhom(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_phanquyen_nhom(p_taikhoan_id integer) RETURNS TABLE(nhom_id integer, manhom character varying, tennhom character varying, is_checked boolean)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT n.id as nhom_id, n.manhom, n.tennhom,
           CASE WHEN tn.taikhoan_id IS NOT NULL THEN true ELSE false END as is_checked
    FROM public.nhomnguoidung n
    LEFT JOIN public.taikhoan_nhom tn ON n.id = tn.nhom_id AND tn.taikhoan_id = p_taikhoan_id
    ORDER BY n.id ASC;
END;
$$;


ALTER FUNCTION public.get_phanquyen_nhom(p_taikhoan_id integer) OWNER TO postgres;

--
-- TOC entry 293 (class 1255 OID 16863)
-- Name: get_phanquyen_vitri(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_phanquyen_vitri(p_taikhoan_id integer) RETURNS TABLE(phongkham_id integer, maphongkham character varying, tenphongkham character varying, is_checked boolean)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        pk.id as phongkham_id, 
        pk.maphongkham, 
        pk.tenphongkham,
        -- Kiểm tra xem phòng khám này có nằm trong bảng trung gian của tài khoản p_taikhoan_id không
        CASE WHEN tp.taikhoan_id IS NOT NULL THEN true ELSE false END as is_checked
    FROM public.phongkham pk
    -- Dùng LEFT JOIN để lấy TOÀN BỘ phòng khám ra, cái nào được cấp quyền rồi thì sẽ map được
    LEFT JOIN public.taikhoan_phongkham tp 
        ON pk.id = tp.phongkham_id AND tp.taikhoan_id = p_taikhoan_id
    ORDER BY pk.id ASC;
END;
$$;


ALTER FUNCTION public.get_phanquyen_vitri(p_taikhoan_id integer) OWNER TO postgres;

--
-- TOC entry 269 (class 1255 OID 16743)
-- Name: get_phongkham(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_phongkham() RETURNS TABLE(id integer, maphongkham character varying, tenphongkham character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT pk.id, pk.maphongkham, pk.tenphongkham 
    FROM public.phongkham pk
    ORDER BY pk.tenphongkham ASC;
END;
$$;


ALTER FUNCTION public.get_phongkham() OWNER TO postgres;

--
-- TOC entry 263 (class 1255 OID 16674)
-- Name: get_quanhe(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_quanhe() RETURNS TABLE(id integer, maquanhe character varying, tenquanhe character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT 
        q.id, 
        q.maquanhe, 
        q.tenquanhe
    FROM public.quanhe q
    ORDER BY q.id ASC;
END;
$$;


ALTER FUNCTION public.get_quanhe() OWNER TO postgres;

--
-- TOC entry 265 (class 1255 OID 16729)
-- Name: get_quanhuyen_by_tinh(character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_quanhuyen_by_tinh(p_matinh character varying) RETURNS TABLE(id integer, maquan character varying, tenquan character varying, matinh character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY SELECT q.id, q.maquan, q.tenquan, q.matinh FROM public.quanhuyen q WHERE q.matinh = p_matinh ORDER BY q.id ASC;
END;
$$;


ALTER FUNCTION public.get_quanhuyen_by_tinh(p_matinh character varying) OWNER TO postgres;

--
-- TOC entry 262 (class 1255 OID 16673)
-- Name: get_quoctich(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_quoctich() RETURNS TABLE(id integer, maquoctich character varying, tenquoctich character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT 
        q.id, 
        q.maquoctich, 
        q.tenquoctich
    FROM public.quoctich q
    ORDER BY q.id ASC;
END;
$$;


ALTER FUNCTION public.get_quoctich() OWNER TO postgres;

--
-- TOC entry 264 (class 1255 OID 16728)
-- Name: get_tinhthanh(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_tinhthanh() RETURNS TABLE(id integer, matinh character varying, tentinh character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY SELECT t.id, t.matinh, t.tentinh FROM public.tinhthanh t ORDER BY t.id ASC;
END;
$$;


ALTER FUNCTION public.get_tinhthanh() OWNER TO postgres;

--
-- TOC entry 266 (class 1255 OID 16730)
-- Name: get_xaphuong_by_quan(character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.get_xaphuong_by_quan(p_maquan character varying) RETURNS TABLE(id integer, maxa character varying, tenxa character varying, maquan character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY SELECT x.id, x.maxa, x.tenxa, x.maquan FROM public.xaphuong x WHERE x.maquan = p_maquan ORDER BY x.id ASC;
END;
$$;


ALTER FUNCTION public.get_xaphuong_by_quan(p_maquan character varying) OWNER TO postgres;

--
-- TOC entry 302 (class 1255 OID 17022)
-- Name: insert_benhnhan(character varying, character varying, date, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, date, character varying, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.insert_benhnhan(p_ma_id character varying, p_hoten character varying, p_ngaysinh date, p_gioitinh character varying, p_maquoctich character varying, p_madantoc character varying, p_manghenghiep character varying, p_sodienthoaibn character varying, p_duong character varying, p_maxa character varying, p_thannhan character varying, p_sodienthoaitn character varying, p_maquanhe character varying, p_cccd character varying, p_ngaycap date, p_noicap character varying, p_loaikham character varying, p_cachthucdenbv character varying, p_matheid character varying) RETURNS TABLE(new_id integer, new_ma_id character varying, new_sohsba character varying)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_new_id integer;
    v_ma_id character varying;
    v_sohsba character varying;
BEGIN
    -- Kiểm tra: Nếu không có Mã BN truyền vào thì sinh mới, nếu có thì xài lại
    IF p_ma_id IS NULL OR p_ma_id = '' THEN
        v_ma_id := nextval('public.seq_ma_bn')::character varying;
    ELSE
        v_ma_id := p_ma_id;
    END IF;

    -- Số HSBA LUÔN LUÔN sinh mới cho mỗi đợt khám
    v_sohsba := nextval('public.seq_hsba')::character varying;

    INSERT INTO public.benhnhan (
        sohsba, ma_id, hoten, ngaysinh, gioitinh, maquoctich, 
        madantoc, manghenghiep, sodienthoaibn, duong, maxa, 
        thannhan, sodienthoaitn, maquanhe, cccd, ngaycap, 
        noicap, loaikham, cachthucdenbv, matheid
    ) VALUES (
        v_sohsba, v_ma_id, p_hoten, p_ngaysinh, p_gioitinh, p_maquoctich, 
        p_madantoc, p_manghenghiep, p_sodienthoaibn, p_duong, p_maxa, 
        p_thannhan, p_sodienthoaitn, p_maquanhe, p_cccd, p_ngaycap, 
        p_noicap, p_loaikham, p_cachthucdenbv, p_matheid
    ) RETURNING id INTO v_new_id;

    RETURN QUERY SELECT v_new_id, v_ma_id, v_sohsba;
END;
$$;


ALTER FUNCTION public.insert_benhnhan(p_ma_id character varying, p_hoten character varying, p_ngaysinh date, p_gioitinh character varying, p_maquoctich character varying, p_madantoc character varying, p_manghenghiep character varying, p_sodienthoaibn character varying, p_duong character varying, p_maxa character varying, p_thannhan character varying, p_sodienthoaitn character varying, p_maquanhe character varying, p_cccd character varying, p_ngaycap date, p_noicap character varying, p_loaikham character varying, p_cachthucdenbv character varying, p_matheid character varying) OWNER TO postgres;

--
-- TOC entry 270 (class 1255 OID 16744)
-- Name: insert_dangkykham(character varying, character varying, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.insert_dangkykham(p_maphongkham character varying, p_dichvukham character varying, p_doituongkham character varying, p_benhnhan_id integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_new_id integer;
BEGIN
    INSERT INTO public.dangkykham (
        maphongkham, dichvukham, doituongkham, benhnhan_id
    ) VALUES (
        p_maphongkham, p_dichvukham, p_doituongkham, p_benhnhan_id
    ) RETURNING id INTO v_new_id;

    RETURN v_new_id;
END;
$$;


ALTER FUNCTION public.insert_dangkykham(p_maphongkham character varying, p_dichvukham character varying, p_doituongkham character varying, p_benhnhan_id integer) OWNER TO postgres;

--
-- TOC entry 283 (class 1255 OID 16845)
-- Name: insert_nhomnguoidung(character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.insert_nhomnguoidung(p_manhom character varying, p_tennhom character varying) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO public.nhomnguoidung (manhom, tennhom, trangthai)
    VALUES (p_manhom, p_tennhom, true);
END;
$$;


ALTER FUNCTION public.insert_nhomnguoidung(p_manhom character varying, p_tennhom character varying) OWNER TO postgres;

--
-- TOC entry 278 (class 1255 OID 16844)
-- Name: insert_taikhoan(character varying, character varying, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.insert_taikhoan(p_tendangnhap character varying, p_hoten character varying, p_congviec character varying, p_khoaphong_id integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO public.taikhoan (tendangnhap, matkhau, hoten, congviec, trangthai, khoaphong_id)
    VALUES (p_tendangnhap, '123456', p_hoten, p_congviec, true, p_khoaphong_id);
END;
$$;


ALTER FUNCTION public.insert_taikhoan(p_tendangnhap character varying, p_hoten character varying, p_congviec character varying, p_khoaphong_id integer) OWNER TO postgres;

--
-- TOC entry 298 (class 1255 OID 17018)
-- Name: save_hoatchat(integer, character varying, character varying, character varying, character varying, character varying, integer, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.save_hoatchat(p_id integer, p_tenhoatchat character varying, p_manhom character varying, p_maduongdung character varying, p_hamluong character varying, p_donvitinh character varying, p_sl_canhbao integer, p_trangthai boolean) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_new_id integer;
BEGIN
    IF p_id > 0 THEN
        -- Nếu có ID thì Cập nhật (Sửa)
        UPDATE public.hoatchat
        SET tenhoatchat = p_tenhoatchat,
            manhom = p_manhom,
            maduongdung = p_maduongdung,
            hamluong = p_hamluong,
            donvitinh = p_donvitinh,
            sl_canhbao_tonkho = p_sl_canhbao,
            trangthai = p_trangthai
        WHERE id = p_id;
        v_new_id := p_id;
    ELSE
        -- Nếu ID = 0 thì Thêm mới
        INSERT INTO public.hoatchat (
            tenhoatchat, manhom, maduongdung, hamluong, donvitinh, sl_canhbao_tonkho, trangthai
        ) VALUES (
            p_tenhoatchat, p_manhom, p_maduongdung, p_hamluong, p_donvitinh, p_sl_canhbao, p_trangthai
        ) RETURNING id INTO v_new_id;
    END IF;

    RETURN v_new_id;
END;
$$;


ALTER FUNCTION public.save_hoatchat(p_id integer, p_tenhoatchat character varying, p_manhom character varying, p_maduongdung character varying, p_hamluong character varying, p_donvitinh character varying, p_sl_canhbao integer, p_trangthai boolean) OWNER TO postgres;

--
-- TOC entry 297 (class 1255 OID 16978)
-- Name: save_tiepdon_bhyt(integer, character varying, date, date, character varying, character varying, boolean, character varying, character varying, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.save_tiepdon_bhyt(p_dangkykham_id integer, p_mathe_bhyt character varying, p_tungay date, p_denngay date, p_macoso_dkkcb character varying, p_diachithe character varying, p_cogiaychuyentuyen boolean, p_macoso_chuyenden character varying, p_maicd_chuyentuyen character varying, p_sochuyenvien character varying, p_malydochuyen character varying, p_phuongtiendichuyen character varying) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO public.tiepdon_bhyt (
        dangkykham_id, mathe_bhyt, tungay, denngay, macoso_dkkcb, diachithe,
        cogiaychuyentuyen, macoso_chuyenden, maicd_chuyentuyen, sochuyenvien, malydochuyen, phuongtiendichuyen
    ) VALUES (
        p_dangkykham_id, p_mathe_bhyt, p_tungay, p_denngay, p_macoso_dkkcb, p_diachithe,
        p_cogiaychuyentuyen, p_macoso_chuyenden, p_maicd_chuyentuyen, p_sochuyenvien, p_malydochuyen, p_phuongtiendichuyen
    )
    ON CONFLICT (dangkykham_id) DO UPDATE SET
        mathe_bhyt = EXCLUDED.mathe_bhyt,
        tungay = EXCLUDED.tungay,
        denngay = EXCLUDED.denngay,
        macoso_dkkcb = EXCLUDED.macoso_dkkcb,
        diachithe = EXCLUDED.diachithe,
        cogiaychuyentuyen = EXCLUDED.cogiaychuyentuyen,
        macoso_chuyenden = EXCLUDED.macoso_chuyenden,
        maicd_chuyentuyen = EXCLUDED.maicd_chuyentuyen,
        sochuyenvien = EXCLUDED.sochuyenvien,
        malydochuyen = EXCLUDED.malydochuyen,
        phuongtiendichuyen = EXCLUDED.phuongtiendichuyen;
END;
$$;


ALTER FUNCTION public.save_tiepdon_bhyt(p_dangkykham_id integer, p_mathe_bhyt character varying, p_tungay date, p_denngay date, p_macoso_dkkcb character varying, p_diachithe character varying, p_cogiaychuyentuyen boolean, p_macoso_chuyenden character varying, p_maicd_chuyentuyen character varying, p_sochuyenvien character varying, p_malydochuyen character varying, p_phuongtiendichuyen character varying) OWNER TO postgres;

--
-- TOC entry 301 (class 1255 OID 17021)
-- Name: search_benhnhan(character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.search_benhnhan(p_keyword character varying) RETURNS TABLE(id integer, sohsba character varying, ma_id character varying, hoten character varying, ngaysinh timestamp without time zone, gioitinh character varying, maquoctich character varying, madantoc character varying, manghenghiep character varying, sodienthoaibn character varying, duong character varying, maxa character varying, thannhan character varying, sodienthoaitn character varying, maquanhe character varying, cccd character varying, ngaycap timestamp without time zone, noicap character varying, loaikham character varying, cachthucdenbv character varying, matheid character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY 
    SELECT 
        b.id, b.sohsba, b.ma_id, b.hoten, 
        b.ngaysinh::timestamp without time zone, -- Ép kiểu timestamp cho Dapper khỏi dỗi
        b.gioitinh, b.maquoctich, b.madantoc, b.manghenghiep, 
        b.sodienthoaibn, b.duong, b.maxa, b.thannhan, b.sodienthoaitn, 
        b.maquanhe, b.cccd, 
        b.ngaycap::timestamp without time zone, 
        b.noicap, b.loaikham, b.cachthucdenbv, b.matheid
    FROM public.benhnhan b
    WHERE b.ma_id = p_keyword 
       OR b.sohsba = p_keyword 
       OR b.cccd = p_keyword
       OR b.sodienthoaibn = p_keyword
       OR b.hoten ILIKE '%' || p_keyword || '%' -- ILIKE là tìm kiếm không phân biệt hoa thường
    ORDER BY b.id DESC 
    LIMIT 50; -- Chặn lại tối đa 50 người để chống lag
END;
$$;


ALTER FUNCTION public.search_benhnhan(p_keyword character varying) OWNER TO postgres;

--
-- TOC entry 274 (class 1255 OID 16825)
-- Name: toggle_nhomnguoidung_status(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.toggle_nhomnguoidung_status(p_id integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE public.nhomnguoidung
    SET trangthai = NOT trangthai
    WHERE id = p_id;
END;
$$;


ALTER FUNCTION public.toggle_nhomnguoidung_status(p_id integer) OWNER TO postgres;

--
-- TOC entry 272 (class 1255 OID 16805)
-- Name: toggle_taikhoan_status(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.toggle_taikhoan_status(p_id integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE public.taikhoan
    SET trangthai = NOT trangthai
    WHERE id = p_id;
END;
$$;


ALTER FUNCTION public.toggle_taikhoan_status(p_id integer) OWNER TO postgres;

--
-- TOC entry 300 (class 1255 OID 17020)
-- Name: update_benhnhan(integer, character varying, date, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, date, character varying, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_benhnhan(p_id integer, p_hoten character varying, p_ngaysinh date, p_gioitinh character varying, p_maquoctich character varying, p_madantoc character varying, p_manghenghiep character varying, p_sodienthoaibn character varying, p_duong character varying, p_maxa character varying, p_thannhan character varying, p_sodienthoaitn character varying, p_maquanhe character varying, p_cccd character varying, p_ngaycap date, p_noicap character varying, p_loaikham character varying, p_cachthucdenbv character varying, p_matheid character varying) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE public.benhnhan
    SET hoten = p_hoten,
        ngaysinh = p_ngaysinh,
        gioitinh = p_gioitinh,
        maquoctich = p_maquoctich,
        madantoc = p_madantoc,
        manghenghiep = p_manghenghiep,
        sodienthoaibn = p_sodienthoaibn,
        duong = p_duong,
        maxa = p_maxa,
        thannhan = p_thannhan,
        sodienthoaitn = p_sodienthoaitn,
        maquanhe = p_maquanhe,
        cccd = p_cccd,
        ngaycap = p_ngaycap,
        noicap = p_noicap,
        loaikham = p_loaikham,
        cachthucdenbv = p_cachthucdenbv,
        matheid = p_matheid
    WHERE id = p_id;
END;
$$;


ALTER FUNCTION public.update_benhnhan(p_id integer, p_hoten character varying, p_ngaysinh date, p_gioitinh character varying, p_maquoctich character varying, p_madantoc character varying, p_manghenghiep character varying, p_sodienthoaibn character varying, p_duong character varying, p_maxa character varying, p_thannhan character varying, p_sodienthoaitn character varying, p_maquanhe character varying, p_cccd character varying, p_ngaycap date, p_noicap character varying, p_loaikham character varying, p_cachthucdenbv character varying, p_matheid character varying) OWNER TO postgres;

--
-- TOC entry 284 (class 1255 OID 16897)
-- Name: update_phanquyen_chucnang(integer, character varying, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_phanquyen_chucnang(p_taikhoan_id integer, p_machucnang character varying, p_is_checked boolean) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF p_is_checked THEN
        INSERT INTO public.taikhoan_chucnang (taikhoan_id, machucnang)
        VALUES (p_taikhoan_id, p_machucnang)
        ON CONFLICT (taikhoan_id, machucnang) DO NOTHING;
    ELSE
        DELETE FROM public.taikhoan_chucnang 
        WHERE taikhoan_id = p_taikhoan_id AND machucnang = p_machucnang;
    END IF;
END;
$$;


ALTER FUNCTION public.update_phanquyen_chucnang(p_taikhoan_id integer, p_machucnang character varying, p_is_checked boolean) OWNER TO postgres;

--
-- TOC entry 295 (class 1255 OID 16916)
-- Name: update_phanquyen_nhom(integer, integer, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_phanquyen_nhom(p_taikhoan_id integer, p_nhom_id integer, p_is_checked boolean) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF p_is_checked THEN
        INSERT INTO public.taikhoan_nhom (taikhoan_id, nhom_id) VALUES (p_taikhoan_id, p_nhom_id)
        ON CONFLICT (taikhoan_id, nhom_id) DO NOTHING;
    ELSE
        DELETE FROM public.taikhoan_nhom WHERE taikhoan_id = p_taikhoan_id AND nhom_id = p_nhom_id;
    END IF;
END;
$$;


ALTER FUNCTION public.update_phanquyen_nhom(p_taikhoan_id integer, p_nhom_id integer, p_is_checked boolean) OWNER TO postgres;

--
-- TOC entry 294 (class 1255 OID 16864)
-- Name: update_phanquyen_vitri(integer, integer, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_phanquyen_vitri(p_taikhoan_id integer, p_phongkham_id integer, p_is_checked boolean) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF p_is_checked THEN
        -- Nếu tích chọn: Thêm vào bảng trung gian (Dùng ON CONFLICT để tránh lỗi nếu lỡ click đúp 2 lần)
        INSERT INTO public.taikhoan_phongkham (taikhoan_id, phongkham_id)
        VALUES (p_taikhoan_id, p_phongkham_id)
        ON CONFLICT (taikhoan_id, phongkham_id) DO NOTHING;
    ELSE
        -- Nếu bỏ tích: Xóa khỏi bảng trung gian
        DELETE FROM public.taikhoan_phongkham 
        WHERE taikhoan_id = p_taikhoan_id AND phongkham_id = p_phongkham_id;
    END IF;
END;
$$;


ALTER FUNCTION public.update_phanquyen_vitri(p_taikhoan_id integer, p_phongkham_id integer, p_is_checked boolean) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 220 (class 1259 OID 16556)
-- Name: benhnhan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.benhnhan (
    id integer NOT NULL,
    sohsba character varying(50),
    ma_id character varying(10),
    hoten character varying(200) NOT NULL,
    ngaysinh date,
    gioitinh character varying(10),
    maquoctich character varying(10),
    madantoc character varying(10),
    manghenghiep character varying(10),
    sodienthoaibn character varying(20),
    duong character varying(200),
    thannhan character varying(50),
    sodienthoaitn character varying(20),
    maquanhe character varying(10),
    cccd character varying(20),
    ngaycap date,
    noicap character varying(50),
    loaikham character varying(50),
    cachthucdenbv character varying(50),
    maxa character varying(10),
    matheid character varying(50)
);


ALTER TABLE public.benhnhan OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16555)
-- Name: benhnhan_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.benhnhan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.benhnhan_id_seq OWNER TO postgres;

--
-- TOC entry 5223 (class 0 OID 0)
-- Dependencies: 219
-- Name: benhnhan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.benhnhan_id_seq OWNED BY public.benhnhan.id;


--
-- TOC entry 245 (class 1259 OID 16778)
-- Name: chucnang; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chucnang (
    machucnang character varying(50) NOT NULL,
    tenchucnang character varying(200) NOT NULL,
    nhomchucnang character varying(100)
);


ALTER TABLE public.chucnang OWNER TO postgres;

--
-- TOC entry 252 (class 1259 OID 16918)
-- Name: cosokcb; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cosokcb (
    macoso character varying(20) NOT NULL,
    tencoso character varying(500) NOT NULL
);


ALTER TABLE public.cosokcb OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16565)
-- Name: dangkykham; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dangkykham (
    id integer NOT NULL,
    maphongkham character varying(50),
    dichvukham character varying(50),
    doituongkham character varying(50),
    benhnhan_id integer,
    thoigiandangky timestamp without time zone DEFAULT now()
);


ALTER TABLE public.dangkykham OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16564)
-- Name: dangkykham_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dangkykham_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dangkykham_id_seq OWNER TO postgres;

--
-- TOC entry 5224 (class 0 OID 0)
-- Dependencies: 221
-- Name: dangkykham_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dangkykham_id_seq OWNED BY public.dangkykham.id;


--
-- TOC entry 224 (class 1259 OID 16571)
-- Name: dantoc; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dantoc (
    id integer NOT NULL,
    madantoc character varying(10) NOT NULL,
    tendantoc character varying(100) NOT NULL
);


ALTER TABLE public.dantoc OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16570)
-- Name: dantoc_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dantoc_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dantoc_id_seq OWNER TO postgres;

--
-- TOC entry 5225 (class 0 OID 0)
-- Dependencies: 223
-- Name: dantoc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dantoc_id_seq OWNED BY public.dantoc.id;


--
-- TOC entry 257 (class 1259 OID 16988)
-- Name: duongdung; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.duongdung (
    maduongdung character varying(20) NOT NULL,
    tenduongdung character varying(255) NOT NULL
);


ALTER TABLE public.duongdung OWNER TO postgres;

--
-- TOC entry 259 (class 1259 OID 16996)
-- Name: hoatchat; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hoatchat (
    id integer NOT NULL,
    tenhoatchat character varying(500) NOT NULL,
    manhom character varying(20),
    maduongdung character varying(20),
    hamluong character varying(100),
    donvitinh character varying(50),
    sl_canhbao_tonkho integer DEFAULT 0,
    trangthai boolean DEFAULT true
);


ALTER TABLE public.hoatchat OWNER TO postgres;

--
-- TOC entry 258 (class 1259 OID 16995)
-- Name: hoatchat_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.hoatchat_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.hoatchat_id_seq OWNER TO postgres;

--
-- TOC entry 5226 (class 0 OID 0)
-- Dependencies: 258
-- Name: hoatchat_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.hoatchat_id_seq OWNED BY public.hoatchat.id;


--
-- TOC entry 253 (class 1259 OID 16927)
-- Name: icd10; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.icd10 (
    maicd character varying(20) NOT NULL,
    tenbenh character varying(500) NOT NULL
);


ALTER TABLE public.icd10 OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16746)
-- Name: khoaphong; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.khoaphong (
    id integer NOT NULL,
    makhoa character varying(50) NOT NULL,
    tenkhoa character varying(150) NOT NULL,
    parent_id integer
);


ALTER TABLE public.khoaphong OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16745)
-- Name: khoaphong_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.khoaphong_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.khoaphong_id_seq OWNER TO postgres;

--
-- TOC entry 5227 (class 0 OID 0)
-- Dependencies: 241
-- Name: khoaphong_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.khoaphong_id_seq OWNED BY public.khoaphong.id;


--
-- TOC entry 254 (class 1259 OID 16936)
-- Name: lydochuyenvien; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lydochuyenvien (
    malydo character varying(20) NOT NULL,
    tenlydo character varying(200) NOT NULL
);


ALTER TABLE public.lydochuyenvien OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16579)
-- Name: nghenghiep; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nghenghiep (
    id integer NOT NULL,
    manghenghiep character varying(10) NOT NULL,
    tennghenghiep character varying(100) NOT NULL
);


ALTER TABLE public.nghenghiep OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16578)
-- Name: nghenghiep_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nghenghiep_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nghenghiep_id_seq OWNER TO postgres;

--
-- TOC entry 5228 (class 0 OID 0)
-- Dependencies: 225
-- Name: nghenghiep_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nghenghiep_id_seq OWNED BY public.nghenghiep.id;


--
-- TOC entry 248 (class 1259 OID 16809)
-- Name: nhomnguoidung; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nhomnguoidung (
    id integer NOT NULL,
    manhom character varying(50) NOT NULL,
    tennhom character varying(100) NOT NULL,
    trangthai boolean DEFAULT true
);


ALTER TABLE public.nhomnguoidung OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 16808)
-- Name: nhomnguoidung_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nhomnguoidung_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nhomnguoidung_id_seq OWNER TO postgres;

--
-- TOC entry 5229 (class 0 OID 0)
-- Dependencies: 247
-- Name: nhomnguoidung_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nhomnguoidung_id_seq OWNED BY public.nhomnguoidung.id;


--
-- TOC entry 256 (class 1259 OID 16979)
-- Name: nhomthuoc; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nhomthuoc (
    manhom character varying(20) NOT NULL,
    tennhom character varying(500) NOT NULL
);


ALTER TABLE public.nhomthuoc OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 16785)
-- Name: phanquyen; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.phanquyen (
    taikhoan_id integer NOT NULL,
    machucnang character varying(50) NOT NULL,
    co_quyen boolean DEFAULT false
);


ALTER TABLE public.phanquyen OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16587)
-- Name: phongkham; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.phongkham (
    id integer NOT NULL,
    maphongkham character varying(10) NOT NULL,
    tenphongkham character varying(100) NOT NULL,
    khoaphong_id integer
);


ALTER TABLE public.phongkham OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16586)
-- Name: phongkham_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.phongkham_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.phongkham_id_seq OWNER TO postgres;

--
-- TOC entry 5230 (class 0 OID 0)
-- Dependencies: 227
-- Name: phongkham_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.phongkham_id_seq OWNED BY public.phongkham.id;


--
-- TOC entry 230 (class 1259 OID 16595)
-- Name: quanhe; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.quanhe (
    id integer NOT NULL,
    maquanhe character varying(10) NOT NULL,
    tenquanhe character varying(100) NOT NULL
);


ALTER TABLE public.quanhe OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16594)
-- Name: quanhe_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.quanhe_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.quanhe_id_seq OWNER TO postgres;

--
-- TOC entry 5231 (class 0 OID 0)
-- Dependencies: 229
-- Name: quanhe_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.quanhe_id_seq OWNED BY public.quanhe.id;


--
-- TOC entry 236 (class 1259 OID 16688)
-- Name: quanhuyen; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.quanhuyen (
    id integer NOT NULL,
    maquan character varying(10) NOT NULL,
    tenquan character varying(100) NOT NULL,
    matinh character varying(10) NOT NULL
);


ALTER TABLE public.quanhuyen OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16687)
-- Name: quanhuyen_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.quanhuyen_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.quanhuyen_id_seq OWNER TO postgres;

--
-- TOC entry 5232 (class 0 OID 0)
-- Dependencies: 235
-- Name: quanhuyen_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.quanhuyen_id_seq OWNED BY public.quanhuyen.id;


--
-- TOC entry 232 (class 1259 OID 16603)
-- Name: quoctich; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.quoctich (
    id integer NOT NULL,
    maquoctich character varying(10) NOT NULL,
    tenquoctich character varying(100) NOT NULL
);


ALTER TABLE public.quoctich OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16602)
-- Name: quoctich_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.quoctich_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.quoctich_id_seq OWNER TO postgres;

--
-- TOC entry 5233 (class 0 OID 0)
-- Dependencies: 231
-- Name: quoctich_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.quoctich_id_seq OWNED BY public.quoctich.id;


--
-- TOC entry 240 (class 1259 OID 16734)
-- Name: seq_hsba; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_hsba
    START WITH 26000000
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_hsba OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16733)
-- Name: seq_ma_bn; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.seq_ma_bn
    START WITH 26000000
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.seq_ma_bn OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 16758)
-- Name: taikhoan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.taikhoan (
    id integer NOT NULL,
    tendangnhap character varying(50) NOT NULL,
    matkhau character varying(255) NOT NULL,
    hoten character varying(100) NOT NULL,
    congviec character varying(50) DEFAULT 'Khac'::character varying,
    khoaphong_id integer,
    trangthai boolean DEFAULT true,
    nhom_id integer
);


ALTER TABLE public.taikhoan OWNER TO postgres;

--
-- TOC entry 250 (class 1259 OID 16877)
-- Name: taikhoan_chucnang; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.taikhoan_chucnang (
    taikhoan_id integer NOT NULL,
    machucnang character varying NOT NULL
);


ALTER TABLE public.taikhoan_chucnang OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 16757)
-- Name: taikhoan_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.taikhoan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.taikhoan_id_seq OWNER TO postgres;

--
-- TOC entry 5234 (class 0 OID 0)
-- Dependencies: 243
-- Name: taikhoan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.taikhoan_id_seq OWNED BY public.taikhoan.id;


--
-- TOC entry 251 (class 1259 OID 16898)
-- Name: taikhoan_nhom; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.taikhoan_nhom (
    taikhoan_id integer NOT NULL,
    nhom_id integer NOT NULL
);


ALTER TABLE public.taikhoan_nhom OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 16846)
-- Name: taikhoan_phongkham; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.taikhoan_phongkham (
    taikhoan_id integer NOT NULL,
    phongkham_id integer NOT NULL
);


ALTER TABLE public.taikhoan_phongkham OWNER TO postgres;

--
-- TOC entry 255 (class 1259 OID 16943)
-- Name: tiepdon_bhyt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tiepdon_bhyt (
    dangkykham_id integer NOT NULL,
    mathe_bhyt character varying(15),
    tungay date,
    denngay date,
    macoso_dkkcb character varying(20),
    diachithe character varying(500),
    cogiaychuyentuyen boolean DEFAULT false,
    macoso_chuyenden character varying(20),
    maicd_chuyentuyen character varying(20),
    sochuyenvien character varying(50),
    malydochuyen character varying(20),
    phuongtiendichuyen character varying(200)
);


ALTER TABLE public.tiepdon_bhyt OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16676)
-- Name: tinhthanh; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tinhthanh (
    id integer NOT NULL,
    matinh character varying(10) NOT NULL,
    tentinh character varying(100) NOT NULL
);


ALTER TABLE public.tinhthanh OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16675)
-- Name: tinhthanh_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tinhthanh_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tinhthanh_id_seq OWNER TO postgres;

--
-- TOC entry 5235 (class 0 OID 0)
-- Dependencies: 233
-- Name: tinhthanh_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tinhthanh_id_seq OWNED BY public.tinhthanh.id;


--
-- TOC entry 238 (class 1259 OID 16706)
-- Name: xaphuong; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.xaphuong (
    id integer NOT NULL,
    maxa character varying(10) NOT NULL,
    tenxa character varying(100) NOT NULL,
    maquan character varying(10) NOT NULL
);


ALTER TABLE public.xaphuong OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16705)
-- Name: xaphuong_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.xaphuong_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.xaphuong_id_seq OWNER TO postgres;

--
-- TOC entry 5236 (class 0 OID 0)
-- Dependencies: 237
-- Name: xaphuong_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.xaphuong_id_seq OWNED BY public.xaphuong.id;


--
-- TOC entry 4952 (class 2604 OID 16559)
-- Name: benhnhan id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan ALTER COLUMN id SET DEFAULT nextval('public.benhnhan_id_seq'::regclass);


--
-- TOC entry 4953 (class 2604 OID 16568)
-- Name: dangkykham id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dangkykham ALTER COLUMN id SET DEFAULT nextval('public.dangkykham_id_seq'::regclass);


--
-- TOC entry 4955 (class 2604 OID 16574)
-- Name: dantoc id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dantoc ALTER COLUMN id SET DEFAULT nextval('public.dantoc_id_seq'::regclass);


--
-- TOC entry 4971 (class 2604 OID 16999)
-- Name: hoatchat id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoatchat ALTER COLUMN id SET DEFAULT nextval('public.hoatchat_id_seq'::regclass);


--
-- TOC entry 4963 (class 2604 OID 16749)
-- Name: khoaphong id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.khoaphong ALTER COLUMN id SET DEFAULT nextval('public.khoaphong_id_seq'::regclass);


--
-- TOC entry 4956 (class 2604 OID 16582)
-- Name: nghenghiep id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nghenghiep ALTER COLUMN id SET DEFAULT nextval('public.nghenghiep_id_seq'::regclass);


--
-- TOC entry 4968 (class 2604 OID 16812)
-- Name: nhomnguoidung id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nhomnguoidung ALTER COLUMN id SET DEFAULT nextval('public.nhomnguoidung_id_seq'::regclass);


--
-- TOC entry 4957 (class 2604 OID 16590)
-- Name: phongkham id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phongkham ALTER COLUMN id SET DEFAULT nextval('public.phongkham_id_seq'::regclass);


--
-- TOC entry 4958 (class 2604 OID 16598)
-- Name: quanhe id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhe ALTER COLUMN id SET DEFAULT nextval('public.quanhe_id_seq'::regclass);


--
-- TOC entry 4961 (class 2604 OID 16691)
-- Name: quanhuyen id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhuyen ALTER COLUMN id SET DEFAULT nextval('public.quanhuyen_id_seq'::regclass);


--
-- TOC entry 4959 (class 2604 OID 16606)
-- Name: quoctich id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quoctich ALTER COLUMN id SET DEFAULT nextval('public.quoctich_id_seq'::regclass);


--
-- TOC entry 4964 (class 2604 OID 16761)
-- Name: taikhoan id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan ALTER COLUMN id SET DEFAULT nextval('public.taikhoan_id_seq'::regclass);


--
-- TOC entry 4960 (class 2604 OID 16679)
-- Name: tinhthanh id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tinhthanh ALTER COLUMN id SET DEFAULT nextval('public.tinhthanh_id_seq'::regclass);


--
-- TOC entry 4962 (class 2604 OID 16709)
-- Name: xaphuong id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.xaphuong ALTER COLUMN id SET DEFAULT nextval('public.xaphuong_id_seq'::regclass);


--
-- TOC entry 4975 (class 2606 OID 16619)
-- Name: benhnhan benhnhan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan
    ADD CONSTRAINT benhnhan_pkey PRIMARY KEY (id);


--
-- TOC entry 5019 (class 2606 OID 16784)
-- Name: chucnang chucnang_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chucnang
    ADD CONSTRAINT chucnang_pkey PRIMARY KEY (machucnang);


--
-- TOC entry 5031 (class 2606 OID 16926)
-- Name: cosokcb cosokcb_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cosokcb
    ADD CONSTRAINT cosokcb_pkey PRIMARY KEY (macoso);


--
-- TOC entry 4977 (class 2606 OID 16621)
-- Name: dangkykham dangkykham_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dangkykham
    ADD CONSTRAINT dangkykham_pkey PRIMARY KEY (id);


--
-- TOC entry 4979 (class 2606 OID 16625)
-- Name: dantoc dantoc_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dantoc
    ADD CONSTRAINT dantoc_id_unique UNIQUE (id);


--
-- TOC entry 4981 (class 2606 OID 16623)
-- Name: dantoc dantoc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dantoc
    ADD CONSTRAINT dantoc_pkey PRIMARY KEY (madantoc);


--
-- TOC entry 5041 (class 2606 OID 16994)
-- Name: duongdung duongdung_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.duongdung
    ADD CONSTRAINT duongdung_pkey PRIMARY KEY (maduongdung);


--
-- TOC entry 5043 (class 2606 OID 17007)
-- Name: hoatchat hoatchat_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoatchat
    ADD CONSTRAINT hoatchat_pkey PRIMARY KEY (id);


--
-- TOC entry 5033 (class 2606 OID 16935)
-- Name: icd10 icd10_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.icd10
    ADD CONSTRAINT icd10_pkey PRIMARY KEY (maicd);


--
-- TOC entry 5011 (class 2606 OID 16756)
-- Name: khoaphong khoaphong_makhoa_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.khoaphong
    ADD CONSTRAINT khoaphong_makhoa_key UNIQUE (makhoa);


--
-- TOC entry 5013 (class 2606 OID 16754)
-- Name: khoaphong khoaphong_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.khoaphong
    ADD CONSTRAINT khoaphong_pkey PRIMARY KEY (id);


--
-- TOC entry 5035 (class 2606 OID 16942)
-- Name: lydochuyenvien lydochuyenvien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lydochuyenvien
    ADD CONSTRAINT lydochuyenvien_pkey PRIMARY KEY (malydo);


--
-- TOC entry 4983 (class 2606 OID 16629)
-- Name: nghenghiep nghenghiep_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nghenghiep
    ADD CONSTRAINT nghenghiep_id_unique UNIQUE (id);


--
-- TOC entry 4985 (class 2606 OID 16627)
-- Name: nghenghiep nghenghiep_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nghenghiep
    ADD CONSTRAINT nghenghiep_pkey PRIMARY KEY (manghenghiep);


--
-- TOC entry 5023 (class 2606 OID 16818)
-- Name: nhomnguoidung nhomnguoidung_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nhomnguoidung
    ADD CONSTRAINT nhomnguoidung_pkey PRIMARY KEY (id);


--
-- TOC entry 5039 (class 2606 OID 16987)
-- Name: nhomthuoc nhomthuoc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nhomthuoc
    ADD CONSTRAINT nhomthuoc_pkey PRIMARY KEY (manhom);


--
-- TOC entry 5021 (class 2606 OID 16792)
-- Name: phanquyen phanquyen_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phanquyen
    ADD CONSTRAINT phanquyen_pkey PRIMARY KEY (taikhoan_id, machucnang);


--
-- TOC entry 4987 (class 2606 OID 16633)
-- Name: phongkham phongkham_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phongkham
    ADD CONSTRAINT phongkham_id_unique UNIQUE (id);


--
-- TOC entry 4989 (class 2606 OID 16631)
-- Name: phongkham phongkham_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phongkham
    ADD CONSTRAINT phongkham_pkey PRIMARY KEY (maphongkham);


--
-- TOC entry 4991 (class 2606 OID 16637)
-- Name: quanhe quanhe_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhe
    ADD CONSTRAINT quanhe_id_unique UNIQUE (id);


--
-- TOC entry 4993 (class 2606 OID 16635)
-- Name: quanhe quanhe_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhe
    ADD CONSTRAINT quanhe_pkey PRIMARY KEY (maquanhe);


--
-- TOC entry 5003 (class 2606 OID 16699)
-- Name: quanhuyen quanhuyen_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhuyen
    ADD CONSTRAINT quanhuyen_id_unique UNIQUE (id);


--
-- TOC entry 5005 (class 2606 OID 16697)
-- Name: quanhuyen quanhuyen_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhuyen
    ADD CONSTRAINT quanhuyen_pkey PRIMARY KEY (maquan);


--
-- TOC entry 4995 (class 2606 OID 16641)
-- Name: quoctich quoctich_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quoctich
    ADD CONSTRAINT quoctich_id_unique UNIQUE (id);


--
-- TOC entry 4997 (class 2606 OID 16639)
-- Name: quoctich quoctich_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quoctich
    ADD CONSTRAINT quoctich_pkey PRIMARY KEY (maquoctich);


--
-- TOC entry 5027 (class 2606 OID 16885)
-- Name: taikhoan_chucnang taikhoan_chucnang_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_chucnang
    ADD CONSTRAINT taikhoan_chucnang_pkey PRIMARY KEY (taikhoan_id, machucnang);


--
-- TOC entry 5029 (class 2606 OID 16904)
-- Name: taikhoan_nhom taikhoan_nhom_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_nhom
    ADD CONSTRAINT taikhoan_nhom_pkey PRIMARY KEY (taikhoan_id, nhom_id);


--
-- TOC entry 5025 (class 2606 OID 16852)
-- Name: taikhoan_phongkham taikhoan_phongkham_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_phongkham
    ADD CONSTRAINT taikhoan_phongkham_pkey PRIMARY KEY (taikhoan_id, phongkham_id);


--
-- TOC entry 5015 (class 2606 OID 16770)
-- Name: taikhoan taikhoan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan
    ADD CONSTRAINT taikhoan_pkey PRIMARY KEY (id);


--
-- TOC entry 5017 (class 2606 OID 16772)
-- Name: taikhoan taikhoan_tendangnhap_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan
    ADD CONSTRAINT taikhoan_tendangnhap_key UNIQUE (tendangnhap);


--
-- TOC entry 5037 (class 2606 OID 16951)
-- Name: tiepdon_bhyt tiepdon_bhyt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tiepdon_bhyt
    ADD CONSTRAINT tiepdon_bhyt_pkey PRIMARY KEY (dangkykham_id);


--
-- TOC entry 4999 (class 2606 OID 16686)
-- Name: tinhthanh tinhthanh_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tinhthanh
    ADD CONSTRAINT tinhthanh_id_unique UNIQUE (id);


--
-- TOC entry 5001 (class 2606 OID 16684)
-- Name: tinhthanh tinhthanh_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tinhthanh
    ADD CONSTRAINT tinhthanh_pkey PRIMARY KEY (matinh);


--
-- TOC entry 5007 (class 2606 OID 16717)
-- Name: xaphuong xaphuong_id_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.xaphuong
    ADD CONSTRAINT xaphuong_id_unique UNIQUE (id);


--
-- TOC entry 5009 (class 2606 OID 16715)
-- Name: xaphuong xaphuong_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.xaphuong
    ADD CONSTRAINT xaphuong_pkey PRIMARY KEY (maxa);


--
-- TOC entry 5044 (class 2606 OID 16646)
-- Name: benhnhan benhnhan_madantoc_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan
    ADD CONSTRAINT benhnhan_madantoc_fkey FOREIGN KEY (madantoc) REFERENCES public.dantoc(madantoc);


--
-- TOC entry 5045 (class 2606 OID 16651)
-- Name: benhnhan benhnhan_manghenghiep_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan
    ADD CONSTRAINT benhnhan_manghenghiep_fkey FOREIGN KEY (manghenghiep) REFERENCES public.nghenghiep(manghenghiep);


--
-- TOC entry 5046 (class 2606 OID 16656)
-- Name: benhnhan benhnhan_maquanhe_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan
    ADD CONSTRAINT benhnhan_maquanhe_fkey FOREIGN KEY (maquanhe) REFERENCES public.quanhe(maquanhe);


--
-- TOC entry 5047 (class 2606 OID 16661)
-- Name: benhnhan benhnhan_maquoctich_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan
    ADD CONSTRAINT benhnhan_maquoctich_fkey FOREIGN KEY (maquoctich) REFERENCES public.quoctich(maquoctich);


--
-- TOC entry 5048 (class 2606 OID 16723)
-- Name: benhnhan benhnhan_maxa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.benhnhan
    ADD CONSTRAINT benhnhan_maxa_fkey FOREIGN KEY (maxa) REFERENCES public.xaphuong(maxa);


--
-- TOC entry 5049 (class 2606 OID 16666)
-- Name: dangkykham dangkykham_maphongkham_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dangkykham
    ADD CONSTRAINT dangkykham_maphongkham_fkey FOREIGN KEY (maphongkham) REFERENCES public.phongkham(maphongkham);


--
-- TOC entry 5050 (class 2606 OID 16737)
-- Name: dangkykham fk_dangkykham_benhnhan; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dangkykham
    ADD CONSTRAINT fk_dangkykham_benhnhan FOREIGN KEY (benhnhan_id) REFERENCES public.benhnhan(id);


--
-- TOC entry 5051 (class 2606 OID 16838)
-- Name: phongkham fk_phongkham_khoaphong; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phongkham
    ADD CONSTRAINT fk_phongkham_khoaphong FOREIGN KEY (khoaphong_id) REFERENCES public.khoaphong(id) ON DELETE SET NULL;


--
-- TOC entry 5054 (class 2606 OID 16820)
-- Name: taikhoan fk_taikhoan_nhom; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan
    ADD CONSTRAINT fk_taikhoan_nhom FOREIGN KEY (nhom_id) REFERENCES public.nhomnguoidung(id) ON DELETE SET NULL;


--
-- TOC entry 5069 (class 2606 OID 17013)
-- Name: hoatchat hoatchat_maduongdung_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoatchat
    ADD CONSTRAINT hoatchat_maduongdung_fkey FOREIGN KEY (maduongdung) REFERENCES public.duongdung(maduongdung);


--
-- TOC entry 5070 (class 2606 OID 17008)
-- Name: hoatchat hoatchat_manhom_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoatchat
    ADD CONSTRAINT hoatchat_manhom_fkey FOREIGN KEY (manhom) REFERENCES public.nhomthuoc(manhom);


--
-- TOC entry 5056 (class 2606 OID 16798)
-- Name: phanquyen phanquyen_machucnang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phanquyen
    ADD CONSTRAINT phanquyen_machucnang_fkey FOREIGN KEY (machucnang) REFERENCES public.chucnang(machucnang) ON DELETE CASCADE;


--
-- TOC entry 5057 (class 2606 OID 16793)
-- Name: phanquyen phanquyen_taikhoan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phanquyen
    ADD CONSTRAINT phanquyen_taikhoan_id_fkey FOREIGN KEY (taikhoan_id) REFERENCES public.taikhoan(id) ON DELETE CASCADE;


--
-- TOC entry 5052 (class 2606 OID 16700)
-- Name: quanhuyen quanhuyen_matinh_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quanhuyen
    ADD CONSTRAINT quanhuyen_matinh_fkey FOREIGN KEY (matinh) REFERENCES public.tinhthanh(matinh) ON DELETE CASCADE;


--
-- TOC entry 5060 (class 2606 OID 16891)
-- Name: taikhoan_chucnang taikhoan_chucnang_machucnang_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_chucnang
    ADD CONSTRAINT taikhoan_chucnang_machucnang_fkey FOREIGN KEY (machucnang) REFERENCES public.chucnang(machucnang) ON DELETE CASCADE;


--
-- TOC entry 5061 (class 2606 OID 16886)
-- Name: taikhoan_chucnang taikhoan_chucnang_taikhoan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_chucnang
    ADD CONSTRAINT taikhoan_chucnang_taikhoan_id_fkey FOREIGN KEY (taikhoan_id) REFERENCES public.taikhoan(id) ON DELETE CASCADE;


--
-- TOC entry 5055 (class 2606 OID 16773)
-- Name: taikhoan taikhoan_khoaphong_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan
    ADD CONSTRAINT taikhoan_khoaphong_id_fkey FOREIGN KEY (khoaphong_id) REFERENCES public.khoaphong(id);


--
-- TOC entry 5062 (class 2606 OID 16910)
-- Name: taikhoan_nhom taikhoan_nhom_nhom_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_nhom
    ADD CONSTRAINT taikhoan_nhom_nhom_id_fkey FOREIGN KEY (nhom_id) REFERENCES public.nhomnguoidung(id) ON DELETE CASCADE;


--
-- TOC entry 5063 (class 2606 OID 16905)
-- Name: taikhoan_nhom taikhoan_nhom_taikhoan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_nhom
    ADD CONSTRAINT taikhoan_nhom_taikhoan_id_fkey FOREIGN KEY (taikhoan_id) REFERENCES public.taikhoan(id) ON DELETE CASCADE;


--
-- TOC entry 5058 (class 2606 OID 16858)
-- Name: taikhoan_phongkham taikhoan_phongkham_phongkham_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_phongkham
    ADD CONSTRAINT taikhoan_phongkham_phongkham_id_fkey FOREIGN KEY (phongkham_id) REFERENCES public.phongkham(id) ON DELETE CASCADE;


--
-- TOC entry 5059 (class 2606 OID 16853)
-- Name: taikhoan_phongkham taikhoan_phongkham_taikhoan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.taikhoan_phongkham
    ADD CONSTRAINT taikhoan_phongkham_taikhoan_id_fkey FOREIGN KEY (taikhoan_id) REFERENCES public.taikhoan(id) ON DELETE CASCADE;


--
-- TOC entry 5064 (class 2606 OID 16952)
-- Name: tiepdon_bhyt tiepdon_bhyt_dangkykham_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tiepdon_bhyt
    ADD CONSTRAINT tiepdon_bhyt_dangkykham_id_fkey FOREIGN KEY (dangkykham_id) REFERENCES public.dangkykham(id) ON DELETE CASCADE;


--
-- TOC entry 5065 (class 2606 OID 16962)
-- Name: tiepdon_bhyt tiepdon_bhyt_macoso_chuyenden_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tiepdon_bhyt
    ADD CONSTRAINT tiepdon_bhyt_macoso_chuyenden_fkey FOREIGN KEY (macoso_chuyenden) REFERENCES public.cosokcb(macoso);


--
-- TOC entry 5066 (class 2606 OID 16957)
-- Name: tiepdon_bhyt tiepdon_bhyt_macoso_dkkcb_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tiepdon_bhyt
    ADD CONSTRAINT tiepdon_bhyt_macoso_dkkcb_fkey FOREIGN KEY (macoso_dkkcb) REFERENCES public.cosokcb(macoso);


--
-- TOC entry 5067 (class 2606 OID 16967)
-- Name: tiepdon_bhyt tiepdon_bhyt_maicd_chuyentuyen_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tiepdon_bhyt
    ADD CONSTRAINT tiepdon_bhyt_maicd_chuyentuyen_fkey FOREIGN KEY (maicd_chuyentuyen) REFERENCES public.icd10(maicd);


--
-- TOC entry 5068 (class 2606 OID 16972)
-- Name: tiepdon_bhyt tiepdon_bhyt_malydochuyen_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tiepdon_bhyt
    ADD CONSTRAINT tiepdon_bhyt_malydochuyen_fkey FOREIGN KEY (malydochuyen) REFERENCES public.lydochuyenvien(malydo);


--
-- TOC entry 5053 (class 2606 OID 16718)
-- Name: xaphuong xaphuong_maquan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.xaphuong
    ADD CONSTRAINT xaphuong_maquan_fkey FOREIGN KEY (maquan) REFERENCES public.quanhuyen(maquan) ON DELETE CASCADE;


-- Completed on 2026-04-18 19:45:52

--
-- PostgreSQL database dump complete
--

\unrestrict pTfVEgebRsbt7djSyzD43S2IfVvS4tp631E4tfyqiCa2FieLr5tFQ15XWd2BLeK

