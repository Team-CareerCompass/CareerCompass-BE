package com.careercompass.board.application;

import com.careercompass.board.crawl.CrawlService;
import com.careercompass.board.domain.Board;
import com.careercompass.board.domain.BoardRepository;
import java.time.Duration;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.task.TaskExecutor;
import org.springframework.stereotype.Component;

/**
 * 등록·재시도 직후의 1회 수집 (#23 #25) — 요청은 최대 {@code app.crawl.request-wait}(기본 4초)만 기다린다.
 *
 * <p>수집은 같은 도메인에 1초 간격을 두므로(#26) 게시글이 N건이면 N초 넘게 걸린다. 예전에는 등록 요청 안에서 끝까지 수집해, 게시글이 10건만 넘어도 앱의 읽기
 * 제한(10초)을 넘겼다. 앱은 실패로 보는데 게시판은 이미 생겨 있어, 다시 누르면 DUPLICATE_BOARD 가 났다.
 *
 * <p>이제 기다리는 시간 안에 끝나면 지금처럼 수집 결과(status·lastCollectedAt)를 담아 돌려주고, 넘으면 응답을 먼저 보내고 수집은 뒤에서 이어 간다.
 * 그때 응답의 lastCollectedAt 은 null 이다(FE 는 null 을 받는다).
 */
@Component
public class InitialCrawl {

  private static final Logger log = LoggerFactory.getLogger(InitialCrawl.class);

  private final CrawlService crawlService;
  private final BoardRepository boardRepository;
  private final TaskExecutor executor;
  private final Duration wait;

  public InitialCrawl(
      CrawlService crawlService,
      BoardRepository boardRepository,
      @Qualifier("applicationTaskExecutor") TaskExecutor executor,
      @Value("${app.crawl.request-wait:4s}") Duration wait) {
    this.crawlService = crawlService;
    this.boardRepository = boardRepository;
    this.executor = executor;
    this.wait = wait;
  }

  /** 커밋된 게시판을 수집하고, 기다리는 시간까지만 기다린 뒤 최신 상태를 다시 읽어 돌려준다. */
  public Board collect(Long boardId) {
    CompletableFuture<Integer> run =
        CompletableFuture.supplyAsync(() -> crawlService.crawlBoard(boardId), executor);
    try {
      run.get(wait.toMillis(), TimeUnit.MILLISECONDS);
    } catch (TimeoutException e) {
      log.info(
          "initial crawl continues in background: board={} waitedMs={}", boardId, wait.toMillis());
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    } catch (ExecutionException e) {
      // crawlBoard 는 수집 실패를 failCount 로 남기고 -1 을 돌려준다. 여기까지 오는 것은 예상 밖의 오류뿐이다
      log.warn("initial crawl error: board={}", boardId, e.getCause());
    }
    return boardRepository.findById(boardId).orElseThrow();
  }
}
